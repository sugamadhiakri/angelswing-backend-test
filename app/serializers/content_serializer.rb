class ContentSerializer
  def initialize(content)
    @content = content
  end

  def as_json(*)
    {
      data: {
        id: content.id,
        type: "content",
        attributes: {
          title: content.title,
          body: content.body,
          createdAt: content.created_at.iso8601,
          updatedAt: content.updated_at.iso8601
        }
      }
    }
  end

  private

  attr_reader :content
end
