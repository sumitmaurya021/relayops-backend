# RelayOps — Backend API

**RelayOps** is a webhook & event-pipeline reliability platform built to prevent silent webhook drops, handle automatic exponential-backoff retries, manage Dead-Letter Queues (DLQ), and provide real-time observability.

## Tech Stack
- **Framework:** Ruby on Rails 8 (API-only mode)
- **Background Jobs:** Sidekiq + Redis
- **Database:** PostgreSQL (relational data + `JSONB` payloads)
- **Security:** `rack-cors`, `rack-attack`, HMAC-SHA256 signature verification
- **Testing:** RSpec (`rspec-rails`)

## Project Structure
- `app/controllers/` — REST JSON API controllers & centralized error handling
- `app/jobs/` — Sidekiq workers for webhook delivery & retries
- `spec/` — RSpec request, model, and job tests

## Local Setup
1. Copy `.env.example` to `.env` and configure your PostgreSQL & Redis credentials:
   ```powershell
   cp .env.example .env
   ```
2. Install dependencies & create database:
   ```powershell
   bundle install
   bundle exec rails db:create db:migrate
   ```
3. Run tests:
   ```powershell
   bundle exec rspec
   ```
4. Start the API server:
   ```powershell
   bundle exec rails server -p 3000
   ```
5. Verify health endpoint: `GET http://localhost:3000/health`
