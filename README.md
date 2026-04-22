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

## Useful Commands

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
