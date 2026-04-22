class ApplicationController < ActionController::API
  private

  attr_reader :current_user

  def authenticate_user!
    token = bearer_token
    return render_invalid_token unless token

    payload = JsonWebToken.decode(token)
    @current_user = User.find_by(id: payload["sub"])

    render_invalid_token unless current_user
  rescue JWT::DecodeError
    render_invalid_token
  end

  def bearer_token
    authorization = request.headers["Authorization"].to_s
    match = authorization.match(/\ABearer ([^\s]+)\z/)

    match&.[](1)
  end

  def render_invalid_token
    render json: { errors: [ { field: "token", message: "is invalid" } ] }, status: :unauthorized
  end
end
