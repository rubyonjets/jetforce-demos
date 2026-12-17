class AssetsController < ActionController::API
  def version
    response.headers["Cache-Control"] = "public, max-age=0, s-maxage=600"
    render json: {version: "one", origin_request: SecureRandom.uuid}
  end
end
