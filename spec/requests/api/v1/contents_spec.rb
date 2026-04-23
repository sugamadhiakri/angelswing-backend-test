require "rails_helper"

RSpec.describe "Api::V1::Contents", type: :request do
  describe "GET /api/v1/content" do
    it "returns all users' content without authentication" do
      john = create_user(email: "john@example.com")
      jane = create_user(email: "jane@example.com")
      john_content = create_content(user: john, title: "Content A")
      jane_content = create_content(user: jane, title: "Content B")

      get "/api/v1/content"

      expect(response).to have_http_status(:ok)
      expect(content_ids).to contain_exactly(john_content.id, jane_content.id)
      expect(content_titles).to contain_exactly("Content A", "Content B")
    end

    it "returns an empty data list when no content exists" do
      get "/api/v1/content"

      expect(response).to have_http_status(:ok)
      expect(parsed_body.fetch("data")).to eq([])
    end
  end

  describe "POST /api/v1/contents" do
    let(:valid_payload) do
      {
        title: "Content A",
        body: "This will be the actual long body for the content."
      }
    end

    it "creates content owned by the authenticated user" do
      user = create_user(email: "john@example.com")

      expect do
        post "/api/v1/contents",
             params: valid_payload,
             headers: bearer_header_for(user),
             as: :json
      end.to change(Content, :count).by(1)

      expect(response).to have_http_status(:created)

      content = Content.last
      data = parsed_body.fetch("data")
      attributes = data.fetch("attributes")

      expect(content.user).to eq(user)
      expect(content.title).to eq("Content A")
      expect(content.body).to eq("This will be the actual long body for the content.")
      expect(data.fetch("id")).to eq(content.id)
      expect(data.fetch("type")).to eq("content")
      expect(attributes.fetch("title")).to eq("Content A")
      expect(attributes.fetch("body")).to eq("This will be the actual long body for the content.")
      expect(Time.iso8601(attributes.fetch("createdAt"))).to be_within(1.second).of(content.created_at)
      expect(Time.iso8601(attributes.fetch("updatedAt"))).to be_within(1.second).of(content.updated_at)
    end

    it "returns 401 without authentication" do
      expect do
        post "/api/v1/contents", params: valid_payload, as: :json
      end.not_to change(Content, :count)

      expect_error(:unauthorized, "token", "is invalid")
    end

    it "returns 401 with an invalid token" do
      expect do
        post "/api/v1/contents",
             params: valid_payload,
             headers: bearer_header("not.a.jwt"),
             as: :json
      end.not_to change(Content, :count)

      expect_error(:unauthorized, "token", "is invalid")
    end

    [
      [ "title", :title, nil ],
      [ "title", :title, "" ],
      [ "body", :body, nil ],
      [ "body", :body, "" ]
    ].each do |field, key, value|
      it "returns 422 when #{field} is #{value.nil? ? 'missing' : 'blank'}" do
        user = create_user(email: "john@example.com")
        payload = value.nil? ? valid_payload.except(key) : valid_payload.merge(key => value)

        expect do
          post "/api/v1/contents",
               params: payload,
               headers: bearer_header_for(user),
               as: :json
        end.not_to change(Content, :count)

        expect_error(:unprocessable_content, field, "can't be blank")
      end
    end
  end

  describe "PUT /api/v1/contents/:id" do
    let(:owner) { create_user(email: "owner@example.com") }
    let(:non_owner) { create_user(email: "non-owner@example.com") }
    let(:content) do
      create_content(
        user: owner,
        title: "Original title",
        body: "Original body"
      )
    end
    let(:valid_payload) do
      {
        title: "Updated title",
        body: "Updated body"
      }
    end

    it "updates content owned by the authenticated user" do
      put "/api/v1/contents/#{content.id}",
          params: valid_payload,
          headers: bearer_header_for(owner),
          as: :json

      expect(response).to have_http_status(:ok)

      content.reload
      data = parsed_body.fetch("data")
      attributes = data.fetch("attributes")

      expect(content.title).to eq("Updated title")
      expect(content.body).to eq("Updated body")
      expect(data.fetch("id")).to eq(content.id)
      expect(data.fetch("type")).to eq("content")
      expect(attributes.fetch("title")).to eq("Updated title")
      expect(attributes.fetch("body")).to eq("Updated body")
      expect(Time.iso8601(attributes.fetch("createdAt"))).to be_within(1.second).of(content.created_at)
      expect(Time.iso8601(attributes.fetch("updatedAt"))).to be_within(1.second).of(content.updated_at)
    end

    it "updates only permitted content fields" do
      put "/api/v1/contents/#{content.id}",
          params: valid_payload.merge(user_id: non_owner.id),
          headers: bearer_header_for(owner),
          as: :json

      expect(response).to have_http_status(:ok)
      expect(content.reload.user).to eq(owner)
      expect(content.title).to eq("Updated title")
      expect(content.body).to eq("Updated body")
    end

    it "returns 401 without authentication" do
      put "/api/v1/contents/#{content.id}",
          params: valid_payload,
          as: :json

      expect_error(:unauthorized, "token", "is invalid")
      expect(content.reload.title).to eq("Original title")
      expect(content.body).to eq("Original body")
    end

    it "returns 403 for a non-owner" do
      put "/api/v1/contents/#{content.id}",
          params: valid_payload,
          headers: bearer_header_for(non_owner),
          as: :json

      expect_error(:forbidden, "content", "is forbidden")
      expect(content.reload.title).to eq("Original title")
      expect(content.body).to eq("Original body")
    end

    it "returns 404 for missing content" do
      put "/api/v1/contents/#{missing_content_id}",
          params: valid_payload,
          headers: bearer_header_for(owner),
          as: :json

      expect_error(:not_found, "content", "not found")
    end

    [
      [ "title", :title, "" ],
      [ "body", :body, "" ]
    ].each do |field, key, value|
      it "returns 422 when #{field} is blank" do
        put "/api/v1/contents/#{content.id}",
            params: valid_payload.merge(key => value),
            headers: bearer_header_for(owner),
            as: :json

        expect_error(:unprocessable_content, field, "can't be blank")
        expect(content.reload.title).to eq("Original title")
        expect(content.body).to eq("Original body")
      end
    end
  end

  describe "DELETE /api/v1/contents/:id" do
    let(:owner) { create_user(email: "owner@example.com") }
    let(:non_owner) { create_user(email: "non-owner@example.com") }
    let!(:content) do
      create_content(
        user: owner,
        title: "Original title",
        body: "Original body"
      )
    end

    it "deletes content owned by the authenticated user" do
      expect do
        delete "/api/v1/contents/#{content.id}",
               headers: bearer_header_for(owner),
               as: :json
      end.to change(Content, :count).by(-1)

      expect(response).to have_http_status(:ok)
      expect(parsed_body).to eq("message" => "Deleted")
    end

    it "returns 401 without authentication" do
      expect do
        delete "/api/v1/contents/#{content.id}", as: :json
      end.not_to change(Content, :count)

      expect_error(:unauthorized, "token", "is invalid")
      expect(Content.exists?(content.id)).to be(true)
    end

    it "returns 403 for a non-owner" do
      expect do
        delete "/api/v1/contents/#{content.id}",
               headers: bearer_header_for(non_owner),
               as: :json
      end.not_to change(Content, :count)

      expect_error(:forbidden, "content", "is forbidden")
      expect(Content.exists?(content.id)).to be(true)
    end

    it "returns 404 for missing content" do
      expect do
        delete "/api/v1/contents/#{missing_content_id}",
               headers: bearer_header_for(owner),
               as: :json
      end.not_to change(Content, :count)

      expect_error(:not_found, "content", "not found")
    end
  end

  describe "Phase 04 route boundaries" do
    it "does not route plural list" do
      expect do
        Rails.application.routes.recognize_path("/api/v1/contents", method: :get)
      end.to raise_error(ActionController::RoutingError)
    end
  end

  def create_user(email:)
    User.create!(
      first_name: "John",
      last_name: "Doe",
      email: email,
      password: "complex_password",
      country: "USA"
    )
  end

  def create_content(user:, title:, body: "This will be the actual long body for the content.")
    Content.create!(title: title, body: body, user: user)
  end

  def bearer_header_for(user)
    bearer_header(JsonWebToken.encode({ sub: user.id }))
  end

  def bearer_header(token)
    { "Authorization" => "Bearer #{token}" }
  end

  def parsed_body
    JSON.parse(response.body)
  end

  def content_ids
    parsed_body.fetch("data").map { |content| content.fetch("id") }
  end

  def content_titles
    parsed_body.fetch("data").map { |content| content.fetch("attributes").fetch("title") }
  end

  def missing_content_id
    Content.maximum(:id).to_i + 1
  end

  def expect_error(status, field, message)
    expect(response).to have_http_status(status)
    expect(parsed_body.fetch("errors")).to include(
      "field" => field,
      "message" => message
    )
  end
end
