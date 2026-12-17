# Run from the demo directory with ruby test/preview.rb.
require "fileutils"
require "json"
require "net/http"
require "open3"
require "securerandom"
require "socket"
require "tmpdir"
require_relative "packaged_preview"

abort "Usage: ruby test/preview.rb [--pack]" unless [[], ["--pack"]].include?(ARGV)

def wait_until(label, seconds: 25)
  deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
  loop do
    return if yield
    raise "Timed out waiting for #{label}" if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.2
  end
end

def with_process(env, *cmd)
  pid = spawn(env, *cmd, pgroup: true, unsetenv_others: true, out: "process.log", err: [:child, :out])
  yield
ensure
  if pid
    begin
      Process.kill("TERM", -pid)
      wait_until("shutdown", seconds: 10) { Process.waitpid(pid, Process::WNOHANG) }
    rescue Errno::ESRCH
      Process.wait(pid)
    rescue RuntimeError
      Process.kill("KILL", -pid)
      Process.wait(pid)
      raise
    end
  end
end

def request(env, path, code, token: env["DEMO_TOKEN"])
  client = Net::HTTP.new("127.0.0.1", @port, nil)
  client.use_ssl = true
  client.ca_file = "local.crt"
  client.open_timeout = client.read_timeout = 3
  req = (path == "/runs") ? Net::HTTP::Post.new(path) : Net::HTTP::Get.new(path)
  req["Authorization"] = "Bearer #{token}" if token
  result = client.request(req)
  return {} if path == "/up" && result.code == "502"
  raise "#{path} returned #{result.code}" unless result.code.to_i == code

  JSON.parse(result.body) if code < 400
end

def sql(statement)
  out, result = Open3.capture2("docker", "exec", @container, "psql", "-XAt", "-U", "postgres", "-d", "preview", "-c", statement)
  raise "Fixture query failed" unless result.success?
  out.strip
end

def web(env, &block)
  return @packaged.web(env, &block) if @packaged

  with_process(env, "bundle", "exec", "puma", "-b", "ssl://127.0.0.1:#{@port}?key=local.key&cert=local.crt", &block)
end

def worker(env, &block)
  return @packaged.worker(env, &block) if @packaged

  with_process(env.except("RAILS_ENV"), "bin/jobs", "start", &block)
end

def exercise(env)
  previous = nil
  2.times do |index|
    if index == 1
      asset = "app/controllers/assets_controller.rb"
      File.write(asset, File.read(asset).sub('version: "one"', 'version: "two"'))
      File.write("db/migrate/20261218000000_add_note.rb", <<~SRC)
        class AddNote < ActiveRecord::Migration[8.1]
          def change
            add_column :demo_runs, :note, :string
          end
        end
      SRC
    end
    @packaged&.build(index + 1)
    hook = "jetforce/hooks/release"
    system(env, hook, unsetenv_others: true, exception: true)
    if system(env.merge("RUN_MIGRATIONS" => "1"), hook, unsetenv_others: true, err: File::NULL)
      raise "An explicit migration target is required"
    end
    raise unless sql("SELECT EXISTS (SELECT FROM information_schema.columns WHERE table_name='demo_runs' AND column_name='note')") == "f"

    migrator = env.except("DATABASE_URL", "DEMO_TOKEN", "SECRET_KEY_BASE").merge(
      "RUN_MIGRATIONS" => "1", "MIGRATION_DATABASE_URL" => env.fetch("DATABASE_URL")
    )
    system(migrator, hook, unsetenv_others: true, exception: true, out: File::NULL)
    raise unless sql("SELECT count(*) FROM schema_migrations") == (index + 2).to_s

    web(env) do
      wait_until("Puma") do
        request(env, "/up", 200, token: nil)["status"] == "ok"
      rescue OpenSSL::SSL::SSLError => error
        raise unless error.message.match?(/unexpected eof|closed connection/i)

        false
      rescue Errno::ECONNREFUSED, Errno::ECONNRESET, EOFError
        false
      end
      request(env, "/runs", 401, token: nil)
      request(env, "/runs", 401, token: "wrong")
      raise if previous && request(env, "/runs/#{previous["id"]}", 200) != previous

      run = request(env, "/runs", 202)
      raise unless run["status"] == "pending"
      path = "/runs/#{run.fetch("id")}"
      request(env, path, 401, token: nil)
      raise unless request(env, path, 200)["status"] == "pending"

      worker(env) do
        wait_until("the worker") do
          previous = request(env, path, 200)
          previous["status"] == "processed" && previous["processed_at"]
        end
        checker = env.merge("APP_URL" => "https://127.0.0.1:#{@port}", "SSL_CERT_FILE" => File.expand_path("local.crt"))
        system(checker, "bin/check-delivery", "direct", run.fetch("id").to_s, %w[one two][index],
          unsetenv_others: true, exception: true)
        if index == 1
          system(checker, "bin/check-run", unsetenv_others: true, exception: true)
        end
      end
    end
    raise unless sql("SELECT count(*) FROM demo_runs WHERE processed_at IS NOT NULL") == %w[1 3][index]
    puts "Release #{index + 1} verified over HTTPS. Both processes stopped and PostgreSQL retained the processed runs."
  end
  raise unless sql("SELECT note IS NULL FROM demo_runs ORDER BY id") == "t\nt\nt"
end

abort "Run with a local Docker socket" unless ENV["DOCKER_HOST"].to_s.empty? &&
  `docker context inspect --format '{{.Endpoints.docker.Host}}'`.start_with?("unix://")
Dir.chdir(File.expand_path("..", __dir__))
Dir.mktmpdir("jetforce-rails-", "/tmp") do |dir|
  # Copy only the demo source. Never migrate the checkout's database.
  FileUtils.cp_r(PackagedPreview::INPUTS, dir)
  FileUtils.mkdir_p("#{dir}/jetforce")
  FileUtils.cp_r("jetforce/hooks", "#{dir}/jetforce")
  Dir.chdir(dir) do
    Dir.mkdir("socket")
    File.chmod(0o777, "socket")
    id, result = Open3.capture2("docker", "run", "-d", "--pull=never", "--network", "none",
      "-e", "POSTGRES_HOST_AUTH_METHOD=trust", "-e", "POSTGRES_DB=preview", "-v", "#{dir}/socket:/preview",
      "postgres:17", "-c", "listen_addresses=", "-c", "unix_socket_directories=/var/run/postgresql,/preview")
    raise "PostgreSQL failed to start" unless result.success?
    @container = id.strip
    begin
      wait_until("PostgreSQL") do
        # The image runs a temporary server during initialization.
        File.socket?("socket/.s.PGSQL.5432") && system("docker", "exec", @container, "sh", "-c",
          'test "$(cat /proc/1/comm)" = postgres && exec pg_isready -h /preview -U postgres -d preview',
          out: File::NULL)
      end
      @port = TCPServer.open("127.0.0.1", 0) { |s| s.addr[1] }
      system("openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1",
        "-subj", "/CN=localhost", "-addext", "subjectAltName=IP:127.0.0.1",
        "-keyout", "local.key", "-out", "local.crt", err: File::NULL, exception: true)
      @packaged = PackagedPreview.new(@port) if ARGV == ["--pack"]
      exercise("PATH" => "#{RbConfig::CONFIG.fetch("bindir")}:#{ENV.fetch("PATH")}",
        "RAILS_ENV" => "production", "HOME" => dir, "BUNDLE_FROZEN" => "true",
        "DATABASE_URL" => "postgresql:///preview?host=#{dir}/socket&user=postgres",
        "DEMO_TOKEN" => SecureRandom.hex, "SECRET_KEY_BASE" => SecureRandom.hex(64))
    ensure
      system("docker", "rm", "-f", "-v", @container, out: File::NULL, exception: true)
      @packaged&.cleanup
    end
  end
end
