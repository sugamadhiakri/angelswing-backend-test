class User < ApplicationRecord
  has_many :contents, dependent: :destroy

  has_secure_password

  before_validation :normalize_email
  before_validation :normalize_country

  validates :first_name, :last_name, :email, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { case_sensitive: false }
  validates :password, presence: true, on: :create

  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase.presence
  end

  def normalize_country
    self.country = country.to_s.strip.presence
  end
end
