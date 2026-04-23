class Api::V1::ContentsController < ApplicationController
  before_action :authenticate_user!, only: [ :create, :update, :destroy ]
  before_action :set_content, only: [ :update, :destroy ]
  before_action :authorize_content_owner!, only: [ :update, :destroy ]

  def public_index
    render json: { data: serialize_collection(Content.order(:id)) }, status: :ok
  end

  def create
    content = current_user.contents.new(content_attributes)

    if content.save
      render json: ContentSerializer.new(content), status: :created
    else
      render json: { errors: validation_errors(content) }, status: :unprocessable_content
    end
  end

  def update
    if content.update(content_attributes)
      render json: ContentSerializer.new(content), status: :ok
    else
      render json: { errors: validation_errors(content) }, status: :unprocessable_content
    end
  end

  def destroy
    content.destroy

    render json: { message: "Deleted" }, status: :ok
  end

  private

  attr_reader :content

  def set_content
    @content = Content.find_by(id: params[:id])

    render_content_error(:not_found, "not found") unless content
  end

  def authorize_content_owner!
    return if performed?
    return if content.user_id == current_user.id

    render_content_error(:forbidden, "is forbidden")
  end

  def render_content_error(status, message)
    render json: { errors: [ { field: "content", message: message } ] }, status: status
  end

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
