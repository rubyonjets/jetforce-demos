require "json"
require "net/http"

class DemoHttp
  def initialize
    origin = URI(ENV.fetch("APP_URL"))
    abort "Set APP_URL to the demo HTTPS origin" unless origin.is_a?(URI::HTTPS) &&
      origin.host && ["", "/"].include?(origin.path) && !origin.userinfo && !origin.query && !origin.fragment
    @token = ENV.fetch("DEMO_TOKEN")
    abort "Set DEMO_TOKEN for the demo" if @token.empty?

    @http = Net::HTTP.new(origin.host, origin.port, nil)
    @http.use_ssl = true
    @http.open_timeout = @http.read_timeout = 5
    @http.max_retries = 0
  end

  def check(request, expected, token: @token)
    request["Authorization"] = "Bearer #{token}" if token
    response = @http.request(request)
    abort "#{request.path} returned HTTP #{response.code}" unless response.code.to_i == expected
    yield response if block_given?
    JSON.parse(response.body) if expected < 400
  end
end
