class UserSerializer
  def initialize(user, token:)
    @user = user
    @token = token
  end

  def as_json(*)
    {
      data: {
        id: user.id,
        type: "users",
        attributes: {
          token: token,
          email: user.email,
          name: user.full_name,
          country: user.country,
          createdAt: user.created_at.iso8601,
          updatedAt: user.updated_at.iso8601
        }
      }
    }
  end

  private

  attr_reader :user, :token
end
