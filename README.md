# Angelswing Backend Test

Rails API assignment scaffold. Docker Compose is the supported local runtime:
it starts the Rails app and a PostgreSQL database together.

Deployment setup is intentionally deferred until later phases.

## Requirements

- Docker Desktop
- Docker Compose

Local Ruby and PostgreSQL are not required for day-to-day development.

## Run Locally

Build and boot the app with PostgreSQL:

```powershell
docker compose up --build
```

The Rails health check is available at:

```text
http://localhost:3000/up
```

Smoke-test signup after the app is running:

```sh
curl -X POST "http://localhost:3000/api/v1/users/signup" \
  -H "Content-Type: application/json" \
  -d '{"firstName":"John","lastName":"Doe","email":"john@example.com","password":"complex_password","country":"USA"}'
```

## Useful Commands

Validate the Compose configuration:

```powershell
docker compose config --quiet
```

Prepare the database:

```powershell
docker compose run --rm web bin/rails db:prepare
```

Run the test suite:

```powershell
docker compose run --rm web bundle exec rspec
```

Run a Rails command inside Docker:

```powershell
docker compose run --rm web bin/rails runner "puts Rails.version"
```

Verify Rails can reach PostgreSQL:

```powershell
docker compose run --rm web bin/rails runner "ActiveRecord::Base.connection.execute('SELECT 1'); puts Rails.version"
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

## Local Configuration

No environment file is required. Compose provides safe local defaults:

- `POSTGRES_DB=angelswing_backend_test_development`
- `POSTGRES_USER=postgres`
- `POSTGRES_PASSWORD=postgres`
- `DATABASE_PORT=5432`
- `HOST_PORT=3000`

If you need local overrides, create a private `.env` file. Env files are ignored
by git and should not be committed.
