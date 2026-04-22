class Api::V1::AuthController < ApplicationController
  wrap_parameters false

  before_action :authenticate_user!, only: :me

  def signin
    auth = signin_payload
    return unless auth

    email = normalized_email(auth[:email])
    password = auth[:password].to_s
    errors = signin_validation_errors(email, password)

    if errors.any?
      render json: { errors: errors }, status: :unprocessable_content
      return
    end

    user = User.find_by(email: email)

    if user&.authenticate(password)
      render json: UserSerializer.new(user, token: token_for(user)), status: :created
    else
      render json: { errors: [ { field: "auth", message: "is invalid" } ] }, status: :unauthorized
    end
  end

  def me
    render json: UserSerializer.new(current_user, token: token_for(current_user)), status: :ok
  end

  private

  def signin_payload
    unless params.key?(:auth)
      render json: { errors: [ { field: "auth", message: "is required" } ] }, status: :unprocessable_content
      return
    end

    auth = params[:auth]

    unless auth.respond_to?(:permit)
      render json: { errors: [ { field: "auth", message: "is invalid" } ] }, status: :unprocessable_content
      return
    end

    auth.permit(:email, :password)
  end

  def signin_validation_errors(email, password)
    errors = []
    errors << { field: "email", message: "can't be blank" } if email.blank?
    errors << { field: "password", message: "can't be blank" } if password.blank?
    errors
  end

  def normalized_email(email)
    email.to_s.strip.downcase.presence
  end

  def token_for(user)
    JsonWebToken.encode({ sub: user.id })
  end
end
