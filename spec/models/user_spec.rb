require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    it "is valid with the required attributes" do
      user = described_class.new(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: "complex_password",
        country: "USA"
      )

      expect(user).to be_valid
    end

    it "requires a first name" do
      user = described_class.new(
        first_name: "",
        last_name: "Doe",
        email: "john@example.com",
        password: "complex_password"
      )

      expect(user).not_to be_valid
      expect(user.errors[:first_name]).to include("can't be blank")
    end

    it "requires a last name" do
      user = described_class.new(
        first_name: "John",
        last_name: "",
        email: "john@example.com",
        password: "complex_password"
      )

      expect(user).not_to be_valid
      expect(user.errors[:last_name]).to include("can't be blank")
    end

    it "requires an email" do
      user = described_class.new(
        first_name: "John",
        last_name: "Doe",
        email: "",
        password: "complex_password"
      )

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("can't be blank")
    end

    it "requires a password" do
      user = described_class.new(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: ""
      )

      expect(user).not_to be_valid
      expect(user.errors[:password]).to include("can't be blank")
    end

    it "rejects invalid email formats" do
      user = described_class.new(
        first_name: "John",
        last_name: "Doe",
        email: "not_an_email.com",
        password: "complex_password"
      )

      expect(user).not_to be_valid
      expect(user.errors[:email]).to include("is invalid")
    end

    it "rejects duplicate emails case-insensitively" do
      described_class.create!(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: "complex_password"
      )

      duplicate = described_class.new(
        first_name: "Jane",
        last_name: "Doe",
        email: "JOHN@example.com",
        password: "complex_password"
      )

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to include("has already been taken")
    end
  end

  describe "normalization" do
    it "strips and downcases email before validation" do
      user = described_class.new(
        first_name: "John",
        last_name: "Doe",
        email: "  JOHN@EXAMPLE.COM  ",
        password: "complex_password"
      )

      user.valid?

      expect(user.email).to eq("john@example.com")
    end

    it "stores blank country as nil" do
      user = described_class.create!(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: "complex_password",
        country: ""
      )

      expect(user.country).to be_nil
    end
  end

  describe "#full_name" do
    it "joins first and last name" do
      user = described_class.new(first_name: "John", last_name: "Doe")

      expect(user.full_name).to eq("John Doe")
    end
  end

  describe "secure password" do
    it "stores a password digest and authenticates the password" do
      user = described_class.create!(
        first_name: "John",
        last_name: "Doe",
        email: "john@example.com",
        password: "complex_password"
      )

      expect(user.password_digest).to be_present
      expect(user.authenticate("complex_password")).to eq(user)
      expect(user.authenticate("wrong_password")).to be false
    end
  end
end
