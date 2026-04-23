class Api::V1::ContentsController < ApplicationController
  before_action :authenticate_user!, only: :create

  def public_index
    render json: { data: serialize_collection(Content.all) }, status: :ok
  end

  def create
    content = current_user.contents.new(content_attributes)

    if content.save
      render json: ContentSerializer.new(content), status: :created
    else
      render json: { errors: validation_errors(content) }, status: :unprocessable_content
    end
  end

  private

  def content_attributes
    params.permit(:title, :body)
  end

  def serialize_collection(contents)
    contents.map { |content| ContentSerializer.new(content).as_json.fetch(:data) }
  end

  def validation_errors(record)
    record.errors.map do |error|
      {
        field: error.attribute.to_s,
        message: error.message
      }
    end.uniq
  end
end
