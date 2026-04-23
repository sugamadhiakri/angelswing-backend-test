require "rails_helper"

RSpec.describe Content, type: :model do
  describe "validations" do
    it "is valid with title, body, and user" do
      content = described_class.new(
        title: "Content A",
        body: "This will be the actual long body for the content.",
        user: user
      )

      expect(content).to be_valid
    end

    it "requires a title" do
      content = described_class.new(
        title: "",
        body: "This will be the actual long body for the content.",
        user: user
      )

      expect(content).not_to be_valid
      expect(content.errors[:title]).to include("can't be blank")
    end

    it "requires a body" do
      content = described_class.new(
        title: "Content A",
        body: "",
        user: user
      )

      expect(content).not_to be_valid
      expect(content.errors[:body]).to include("can't be blank")
    end

    it "requires a user" do
      content = described_class.new(
        title: "Content A",
        body: "This will be the actual long body for the content."
      )

      expect(content).not_to be_valid
      expect(content.errors[:user]).to include("must exist")
    end
  end

  def user
    @user ||= User.create!(
      first_name: "John",
      last_name: "Doe",
      email: "john@example.com",
      password: "complex_password"
    )
  end
end
