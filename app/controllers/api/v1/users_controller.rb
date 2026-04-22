class Api::V1::UsersController < ApplicationController
  def signup
    user = User.new(user_attributes)

    if user.save
      token = JsonWebToken.encode({ sub: user.id })
      render json: UserSerializer.new(user, token: token), status: :created
    else
      render json: { errors: validation_errors(user) }, status: :unprocessable_content
    end
  rescue ActiveRecord::RecordNotUnique
    render json: { errors: [ duplicate_email_error ] }, status: :unprocessable_content
  end

  private

  def user_attributes
    permitted = params.permit(:firstName, :lastName, :email, :password, :country)

    {
      first_name: permitted[:firstName],
      last_name: permitted[:lastName],
      email: permitted[:email],
      password: permitted[:password],
      country: permitted[:country]
    }
  end

  def validation_errors(record)
    record.errors.map do |error|
      {
        field: api_field_name(error.attribute),
        message: error.message
      }
    end.uniq
  end

  def api_field_name(attribute)
    {
      first_name: "firstName",
      last_name: "lastName",
      password_digest: "password"
    }.fetch(attribute, attribute.to_s)
  end

  def duplicate_email_error
    {
      field: "email",
      message: "has already been taken"
    }
  end
end
