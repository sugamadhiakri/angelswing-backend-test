# Angelswing Backend Test

Rails API implementation for the Angelswing backend coding assignment.

The app is deployed on Fly.io:

```text
https://sugam-angelswing-backend.fly.dev
```

Health check:

```text
https://sugam-angelswing-backend.fly.dev/up
```

## Demo Credentials

Use this seeded account for review:

```text
email: reviewer.demo@angelswing.test
password: ReviewDemo123!
```

The demo data also seeds three content rows for public listing checks.

## Requirements

- Docker Desktop
- Docker Compose
- Ruby 3.3.11 and Rails 8.1.3 inside the Docker image
- PostgreSQL 16 via Docker Compose locally

Local Ruby and PostgreSQL are not required for day-to-day development.

## Run Locally

Build and boot the app with PostgreSQL:

```powershell
docker compose up --build
```

The local Rails health check is available at:

```text
http://localhost:3000/up
```

Prepare or migrate the local database:

```powershell
docker compose run --rm web bin/rails db:prepare
```

Seed demo review data:

```powershell
docker compose run --rm web bin/rails db:seed
```

Stop containers while keeping the database volume:

```powershell
docker compose down
```

Reset to a fresh local database:

```powershell
docker compose down -v
docker compose up --build
```

## Test And Quality Checks

Run the full request/model test suite:

```powershell
docker compose run --rm web bundle exec rspec
```

Run RuboCop:

```powershell
docker compose run --rm web bin/rubocop
```

Optional checks:

```powershell
docker compose run --rm web bin/bundler-audit
docker compose run --rm web bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error
```

## API Overview

All assignment routes are under `/api/v1`.

| Method | Path | Auth | Notes |
| --- | --- | --- | --- |
| `POST` | `/api/v1/users/signup` | No | Creates a user and returns user JSON with a JWT. |
| `POST` | `/api/v1/auth/signin` | No | Authenticates with `auth.email` and `auth.password`, returning user JSON with a JWT. |
| `GET` | `/api/v1/content` | No | Returns all content rows ordered by `id`. |
| `POST` | `/api/v1/contents` | Bearer token | Creates content owned by the authenticated user. |
| `PUT` | `/api/v1/contents/:id` | Bearer token | Updates owned content; non-owners receive `403`. |
| `DELETE` | `/api/v1/contents/:id` | Bearer token | Deletes owned content; non-owners receive `403`. |
| `GET` | `/api/v1/auth/me` | Bearer token | Verification helper that returns the current user. This endpoint is intentionally documented but is outside the original Postman contract. |

The project uses Rails `has_secure_password` and JWT bearer auth. Devise is not used.

## Hosted Smoke Examples

Sign in with the demo reviewer account:

```sh
curl -X POST "https://sugam-angelswing-backend.fly.dev/api/v1/auth/signin" \
  -H "Content-Type: application/json" \
  -d '{"auth":{"email":"reviewer.demo@angelswing.test","password":"ReviewDemo123!"}}'
```

List seeded content without authentication:

```sh
curl "https://sugam-angelswing-backend.fly.dev/api/v1/content"
```

Create content with a bearer token:

```sh
curl -X POST "https://sugam-angelswing-backend.fly.dev/api/v1/contents" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <token>" \
  -d '{"title":"Review smoke title","body":"Review smoke body"}'
```

## Postman Collection

The duplicated Postman collection is committed here:

```text
postman_collection_duplicate.json
```

GitHub link:

```text
https://github.com/sugamadhiakri/angelswing-backend-test/blob/master/postman_collection_duplicate.json
```

Published Postman documentation:

```text
https://documenter.getpostman.com/view/14384546/2sBXqGq1ZA
```

The collection variables are set for the hosted Fly app:

```text
SCHEME=https
SERVER=sugam-angelswing-backend.fly.dev
VERSION=api/v1
```

## Deployment

Fly configuration is tracked in `fly.toml`.

- App: `sugam-angelswing-backend`
- URL: `https://sugam-angelswing-backend.fly.dev`
- Region: `ord`
- Database: Fly Managed Postgres `sugam-angelswing-backend-db`
- Release command: `./bin/rails db:prepare`

Required Fly secrets:

```text
RAILS_MASTER_KEY
DATABASE_URL
DIRECT_DATABASE_URL
```
