require "rails_helper"

RSpec.describe "Api::V1::Users", type: :request do
  describe "POST /api/v1/users/signup" do
    let(:valid_payload) do
      {
        firstName: "John",
        lastName: "Doe",
        email: "  JOHN@email.com  ",
        password: "complex_password",
        country: "USA"
      }
    end

    it "creates a user and returns the Postman-shaped response" do
      expect do
        post "/api/v1/users/signup", params: valid_payload, as: :json
      end.to change(User, :count).by(1)

      expect(response).to have_http_status(:created)

      user = User.last
      body = JSON.parse(response.body)
      data = body.fetch("data")
      attributes = data.fetch("attributes")

      expect(user.first_name).to eq("John")
      expect(user.last_name).to eq("Doe")
      expect(user.email).to eq("john@email.com")
      expect(user.country).to eq("USA")
      expect(user.authenticate("complex_password")).to eq(user)

      expect(data.fetch("id")).to eq(user.id)
      expect(data.fetch("type")).to eq("users")
      expect(attributes.fetch("email")).to eq("john@email.com")
      expect(attributes.fetch("name")).to eq("John Doe")
      expect(attributes.fetch("country")).to eq("USA")
      expect(Time.iso8601(attributes.fetch("createdAt"))).to be_within(1.second).of(user.created_at)
      expect(Time.iso8601(attributes.fetch("updatedAt"))).to be_within(1.second).of(user.updated_at)

      token = attributes.fetch("token")
      payload, = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: "HS256" })
      expect(payload.fetch("sub")).to eq(user.id)

      expect(response.body).not_to include("password")
      expect(response.body).not_to include("passwordDigest")
      expect(response.body).not_to include("password_digest")
    end

    it "creates a user without country and returns country as null" do
      payload = valid_payload.except(:country)

      post "/api/v1/users/signup", params: payload, as: :json

      expect(response).to have_http_status(:created)

      user = User.last
      attributes = JSON.parse(response.body).fetch("data").fetch("attributes")

      expect(user.country).to be_nil
      expect(attributes.fetch("country")).to be_nil
    end

    [
      [ "firstName", :firstName, "can't be blank" ],
      [ "lastName", :lastName, "can't be blank" ],
      [ "email", :email, "can't be blank" ],
      [ "password", :password, "can't be blank" ]
    ].each do |field, key, message|
      it "returns 422 when #{field} is missing" do
        post "/api/v1/users/signup", params: valid_payload.except(key), as: :json

        expect_error(field, message)
      end

      it "returns 422 when #{field} is blank" do
        post "/api/v1/users/signup", params: valid_payload.merge(key => ""), as: :json

        expect_error(field, message)
      end
    end

    it "returns 422 for an invalid email" do
      post "/api/v1/users/signup", params: valid_payload.merge(email: "not_an_email.com"), as: :json

      expect_error("email", "is invalid")
    end

    it "returns 422 for a duplicate email" do
      User.create!(
        first_name: "Jane",
        last_name: "Doe",
        email: "john@email.com",
        password: "complex_password"
      )

      post "/api/v1/users/signup", params: valid_payload.merge(email: "john@email.com"), as: :json

      expect_error("email", "has already been taken")
    end

    it "returns 422 for a duplicate email with different casing" do
      User.create!(
        first_name: "Jane",
        last_name: "Doe",
        email: "john@email.com",
        password: "complex_password"
      )

      post "/api/v1/users/signup", params: valid_payload.merge(email: "JOHN@email.com"), as: :json

      expect_error("email", "has already been taken")
    end

    it "returns 422 when the database unique index rejects a duplicate email" do
      allow_any_instance_of(User).to receive(:save).and_raise(ActiveRecord::RecordNotUnique)

      post "/api/v1/users/signup", params: valid_payload, as: :json

      expect_error("email", "has already been taken")
    end
  end

  def expect_error(field, message)
    expect(response).to have_http_status(422)

    body = JSON.parse(response.body)
    expect(body.fetch("errors")).to include(
      "field" => field,
      "message" => message
    )
  end
end
