def upsert_user!(email:, first_name:, last_name:, password:, country:)
  user = User.find_or_initialize_by(email: email)
  user.first_name = first_name
  user.last_name = last_name
  user.country = country
  user.password = password
  user.password_confirmation = password
  user.save!
  user
end

def upsert_content!(user:, title:, body:)
  content = user.contents.find_or_initialize_by(title: title)
  content.body = body
  content.save!
  content
end

reviewer = upsert_user!(
  email: "reviewer.demo@angelswing.test",
  first_name: "Reviewer",
  last_name: "Demo",
  password: "ReviewDemo123!",
  country: "USA"
)

author = upsert_user!(
  email: "sample.author@angelswing.test",
  first_name: "Sample",
  last_name: "Author",
  password: "SampleAuthor123!",
  country: "Nepal"
)

[
  {
    user: reviewer,
    title: "Fly Review Checklist",
    body: "This seeded content proves the public list endpoint is working on the hosted deployment."
  },
  {
    user: author,
    title: "Ownership Rules Demo",
    body: "This seeded row belongs to the secondary author account and helps verify ownership boundaries."
  },
  {
    user: reviewer,
    title: "Hosted API Smoke Test",
    body: "After deployment, use this data plus a temporary content row to verify create, update, and delete flows."
  }
].each do |attributes|
  upsert_content!(**attributes)
end

puts "Seeded #{User.where(email: [ reviewer.email, author.email ]).count} users and 3 contents."
