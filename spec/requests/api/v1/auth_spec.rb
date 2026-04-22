require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/signin" do
    let!(:user) { create_user(email: "john@email.com", password: "complex_password") }
    let(:valid_payload) do
      {
        auth: {
          email: "john@email.com",
          password: "complex_password"
        }
      }
    end

    it "returns the serialized user with a JWT for valid credentials" do
      post "/api/v1/auth/signin", params: valid_payload, as: :json

      expect(response).to have_http_status(:created)

      data = parsed_body.fetch("data")
      attributes = data.fetch("attributes")

      expect(data.fetch("id")).to eq(user.id)
      expect(data.fetch("type")).to eq("users")
      expect(attributes.fetch("email")).to eq("john@email.com")
      expect(attributes.fetch("name")).to eq("John Doe")
      expect(attributes.fetch("country")).to eq("USA")
      expect(Time.iso8601(attributes.fetch("createdAt"))).to be_within(1.second).of(user.created_at)
      expect(Time.iso8601(attributes.fetch("updatedAt"))).to be_within(1.second).of(user.updated_at)

      expect(decoded_sub(attributes.fetch("token"))).to eq(user.id)
      expect(response.body).not_to include("password")
      expect(response.body).not_to include("passwordDigest")
      expect(response.body).not_to include("password_digest")
    end

    it "normalizes email casing and whitespace before lookup" do
      post "/api/v1/auth/signin",
           params: { auth: { email: "  JOHN@email.com  ", password: "complex_password" } },
           as: :json

      expect(response).to have_http_status(:created)
      expect(parsed_body.dig("data", "attributes", "email")).to eq("john@email.com")
    end

    it "returns 401 for an unknown email" do
      post "/api/v1/auth/signin",
           params: { auth: { email: "missing@email.com", password: "complex_password" } },
           as: :json

      expect_error(:unauthorized, "auth", "is invalid")
    end

    it "returns 401 for a wrong password" do
      post "/api/v1/auth/signin",
           params: { auth: { email: "john@email.com", password: "wrong_password" } },
           as: :json

      expect_error(:unauthorized, "auth", "is invalid")
    end

    it "returns 422 when auth is missing" do
      post "/api/v1/auth/signin", params: {}, as: :json

      expect_error(:unprocessable_content, "auth", "is required")
    end

    it "returns 422 when auth is malformed" do
      post "/api/v1/auth/signin", params: { auth: "john@email.com" }, as: :json

      expect_error(:unprocessable_content, "auth", "is invalid")
    end

    it "returns 422 when credentials are sent at the top level" do
      post "/api/v1/auth/signin",
           params: { email: "john@email.com", password: "complex_password" },
           as: :json

      expect_error(:unprocessable_content, "auth", "is required")
    end

    [
      [ "email", { auth: { password: "complex_password" } } ],
      [ "email", { auth: { email: "", password: "complex_password" } } ],
      [ "password", { auth: { email: "john@email.com" } } ],
      [ "password", { auth: { email: "john@email.com", password: "" } } ]
    ].each do |field, payload|
      it "returns 422 when #{field} is missing or blank" do
        post "/api/v1/auth/signin", params: payload, as: :json

        expect_error(:unprocessable_content, field, "can't be blank")
      end
    end
  end

  describe "GET /api/v1/auth/me" do
    let!(:user) { create_user(email: "john@email.com", password: "complex_password") }

    it "returns the current user for a valid signup token" do
      post "/api/v1/users/signup",
           params: {
             firstName: "Jane",
             lastName: "Doe",
             email: "jane@email.com",
             password: "complex_password",
             country: "Nepal"
           },
           as: :json

      token = parsed_body.dig("data", "attributes", "token")

      get "/api/v1/auth/me", headers: bearer_header(token)

      expect(response).to have_http_status(:ok)

      data = parsed_body.fetch("data")
      attributes = data.fetch("attributes")
      created_user = User.find_by!(email: "jane@email.com")

      expect(data.fetch("id")).to eq(created_user.id)
      expect(data.fetch("type")).to eq("users")
      expect(attributes.fetch("email")).to eq("jane@email.com")
      expect(attributes.fetch("name")).to eq("Jane Doe")
      expect(attributes.fetch("country")).to eq("Nepal")
      expect(decoded_sub(attributes.fetch("token"))).to eq(created_user.id)
    end

    it "returns the current user for a valid signin token" do
      post "/api/v1/auth/signin",
           params: { auth: { email: user.email, password: "complex_password" } },
           as: :json

      token = parsed_body.dig("data", "attributes", "token")

      get "/api/v1/auth/me", headers: bearer_header(token)

      expect(response).to have_http_status(:ok)
      expect(parsed_body.dig("data", "id")).to eq(user.id)
      expect(parsed_body.dig("data", "attributes", "email")).to eq("john@email.com")
      expect(decoded_sub(parsed_body.dig("data", "attributes", "token"))).to eq(user.id)
    end

    it "returns 401 when Authorization is missing" do
      get "/api/v1/auth/me"

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for a raw token without the Bearer scheme" do
      get "/api/v1/auth/me", headers: { "Authorization" => JsonWebToken.encode({ sub: user.id }) }

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for a non-Bearer scheme" do
      get "/api/v1/auth/me", headers: { "Authorization" => "Token #{JsonWebToken.encode({ sub: user.id })}" }

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for lowercase bearer scheme casing" do
      get "/api/v1/auth/me", headers: { "Authorization" => "bearer #{JsonWebToken.encode({ sub: user.id })}" }

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for a malformed Bearer header" do
      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{JsonWebToken.encode({ sub: user.id })} extra" }

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for an invalid JWT" do
      get "/api/v1/auth/me", headers: bearer_header("not.a.jwt")

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 for an expired JWT" do
      expired_token = JsonWebToken.encode({ sub: user.id }, expires_at: 1.hour.ago)

      get "/api/v1/auth/me", headers: bearer_header(expired_token)

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 when the token user no longer exists" do
      token = JsonWebToken.encode({ sub: user.id })
      user.destroy!

      get "/api/v1/auth/me", headers: bearer_header(token)

      expect_error(:unauthorized, "token", "is invalid")
    end
  end

  def create_user(email:, password:)
    User.create!(
      first_name: "John",
      last_name: "Doe",
      email: email,
      password: password,
      country: "USA"
    )
  end

  def bearer_header(token)
    { "Authorization" => "Bearer #{token}" }
  end

  def decoded_sub(token)
    payload, = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: "HS256" })
    payload.fetch("sub")
  end

  def parsed_body
    JSON.parse(response.body)
  end

  def expect_error(status, field, message)
    expect(response).to have_http_status(status)
    expect(parsed_body.fetch("errors")).to include(
      "field" => field,
      "message" => message
    )
  end
end
