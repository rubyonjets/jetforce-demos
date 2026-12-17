# Two local Buildpacks releases with the same commands as the ECS services.
# The HTTPS sidecar uses the web container's loopback interface.
class PackagedPreview
  INPUTS = %w[.ruby-version Gemfile Gemfile.lock Procfile Rakefile app bin config config.ru db].freeze

  def initialize(port)
    @name = "jetforce-preview-#{SecureRandom.hex(8)}"
    @port = port
    @images = []
    @volumes = %w[build launch].to_h { |kind| [kind, "#{@name}-#{kind}"] }
    @platform = "linux/#{`docker image inspect heroku/builder:24 --format '{{.Architecture}}'`.strip}"
    raise "Cache a native Heroku builder first" unless %w[linux/arm64 linux/amd64].include?(@platform)

    File.write("Caddyfile", <<~CONFIG)
      {
        admin off
        default_sni 127.0.0.1
        auto_https off
      }
      :8443 {
        tls /certs/local.crt /certs/local.key
        reverse_proxy 127.0.0.1:8080
      }
    CONFIG
  end

  def build(version)
    @image = "#{@name}:v#{version}"
    Dir.mktmpdir("pack-", Dir.pwd) do |source|
      FileUtils.cp_r(INPUTS, source)
      caches = @volumes.flat_map { |kind, name| ["--cache", "type=#{kind};format=volume;name=#{name}"] }
      @images << @image
      system({"HOME" => Dir.pwd}, "pack", "build", @image, "--path", source,
        "--builder", "heroku/builder:24", "--run-image", "heroku/heroku:24",
        "--platform", @platform, "--pull-policy", "never", *caches, exception: true)
    end
  end

  def web(env)
    container(env, ["-p", "127.0.0.1:#{@port}:8443"], @image) do |id|
      mounts = %w[local.crt local.key Caddyfile].flat_map { |f| ["-v", "#{Dir.pwd}/#{f}:/certs/#{f}:ro"] }
      container({}, ["--network", "container:#{id}", *mounts], "caddy:latest", "caddy", "run", "--config", "/certs/Caddyfile") do
        yield
        check_logs(id, "Completed 202")
      end
    end
  end

  def worker(env)
    container(env, ["--network", "none"], @image, "bin/jobs", "start") do |id|
      yield
      check_logs(id, "Performed ProcessDemoRunJob")
    end
  end

  def cleanup
    @images.each { |image| remove("image", image) }
    @volumes.each_value { |volume| remove("volume", volume) }
  end

  private

  def check_logs(id, marker)
    logs, result = Open3.capture2e("docker", "logs", id)
    raise "Missing log entry for #{marker}" unless result.success? && logs.include?(marker)
  end

  def remove(kind, name)
    return unless system("docker", kind, "inspect", name, out: File::NULL, err: File::NULL)

    system("docker", kind, "rm", name, out: File::NULL, exception: true)
  end

  def container(env, args, image, *cmd)
    variables = {}
    if image == @image
      variables = env.slice("DEMO_TOKEN", "SECRET_KEY_BASE").merge("DATABASE_URL" => "postgresql:///preview?host=/preview&user=postgres")
      args += ["-v", "#{Dir.pwd}/socket:/preview", *variables.keys.flat_map { |name| ["-e", name] }]
    end
    id, result = Open3.capture2(variables, "docker", "run", "-d", "--pull=never", *args, image, *cmd)
    raise "Failed to start #{image}" unless result.success?

    begin
      yield id.strip
    ensure
      system("docker", "rm", "-f", "-v", id.strip, out: File::NULL, exception: true)
    end
  end
end
