# ⏳ TimeEcho — API Backend

TimeEcho is a secure, digital time-capsule platform designed to capture personal evolution, emotional shifts, and life predictions across time. This repository (`time_echo`) is the **API-only Ruby on Rails 8 backend**.

---

## ✨ Core Backend Features

- **Future Letters (Digital Capsules)**: Schedule encrypted letters for future delivery dates with timezone-aware release logic, optional special-date prompts, and post-delivery notes from today.
- **Active Record Encryption**: Protects sensitive letter titles, letter content, notes, and life predictions/realities at rest using Rails Active Record Encryption (`encrypts :title`, `encrypts :content`, `encrypts :note`, `encrypts :prediction`, `encrypts :reality`).
- **Digital Postage Stamps Catalog**: Manage and serve dynamic postage stamps organized by category (`small-things`, `places-i-inhabit`, `stored-thoughts`, `passage-of-time`), with vector SVG content, search by name/slug/category, and status filtering.
- **Inspirations & Special Dates Catalogs**:
  - **Inspirations**: Localized writing prompts with search, status filtering, and ETag caching.
  - **Special Dates**: Curated catalog of seasonal, national, and personal occasions (including Birthday) with country/category filtering, upcoming occurrence calculations, and structured prompt questions saved as letter answers.
- **Personal Evolution Tracking**:
  - **Emotional Snapshots**: Record Happiness, Anxiety, and Motivation (1–10) when writing. Compute baseline shifts and emotional evolution upon delivery.
  - **Predictions vs. Reality**: Track future predictions across life categories (`city`, `salary`, `relationship`, `career`, `achievement`, `happiness`). Compare past forecasts with present outcomes upon unlock.
- **Flexible Authentication & Account Security**: Passwordless magic link login (via Resend), email/password registration and reset flows, and OAuth 2.0 sign-in/identity linking (Google & Facebook).
- **Background Job Scheduling (GoodJob)**: Database-backed Active Job queuing and cron execution for daily automated delivery dispatch (`0 0 * * *`) and hourly token cleanup (`0 * * * *`).
- **Observability & Audit Logging**: Product analytics with PostHog (`posthog-ruby`), error tracking with GlitchTip / Sentry (`sentry-rails`), and immutable `AuditLog` tracking across critical lifecycle mutations.
- **Interactive OpenAPI Documentation**: Swagger UI served directly at `/api-docs` via Rswag.

---

## 🏛️ System Architecture & Design Patterns

TimeEcho adopts a layered, highly decoupled API architecture:

1. **RESTful API Controllers (`app/controllers/api/v1/`)**:
   - Thin controllers inheriting from `Api::V1::BaseController < ActionController::API`.
   - Adhere strictly to RESTful actions (`index`, `show`, `create`, `update`, `destroy`).
   - Standardized exception mapping via `ErrorHandler` concern.
   - Standardized pagination via `Pagy` clamped to a maximum of 100 items per page.
2. **Form Objects (`app/forms/`)**:
   - Complex multi-model schema validation.
   - `LetterForm`: Atomically validates and persists `Letter`, `EmotionalSnapshot`, optional digital `Stamp` (via `stamp_slug` or `stamp_id`), optional `SpecialDate` + `LetterQuestionAnswer` records, and nested `Prediction` records in a single database transaction with IANA timezone conversion.
   - `MagicLinkForm`: Normalizes and validates email addresses for authentication.
3. **Service Objects (`app/services/`)**:
   - Encapsulate single-responsibility business workflows (`Letters::*`, `Auth::*`, `Oauth::*`, `Analytics::*`, `Settings::*`, `SpecialDates::*`).
   - Return clean `Result` objects unwrapped by `ResultHandler#unwrap!`.
4. **Query Objects (`app/queries/`)**:
   - `UserTimelineQuery`: Scopes active or archived letters for an authenticated user, paired with eager loading (`includes(:emotional_snapshot, :predictions, :special_date, :question_answers, stamp: :stamp_category)`) in `LettersController#index` to eliminate $N+1$ queries.
   - `PendingLettersQuery`: Selects letters due for delivery using high-concurrency row locking (`FOR UPDATE SKIP LOCKED`) inside a transaction.
   - `SpecialDates::UpcomingQuery`: Computes upcoming special date occurrences filtered by country and category, ordered by next occurrence and position.
5. **Jbuilder JSON Serialization (`app/views/api/v1/`)**:
   - Formats API responses into standardized JSON envelopes (`data`, `meta`, and `error`) with `camelCase` keys.
6. **Policy Layer (`app/policies/`)**:
   - Fine-grained access control (`LetterPolicy` locks letters strictly to their creator's authenticated email).
7. **Background Jobs & Tasks (GoodJob)**:
   - `Letters::DispatchPendingJob`: Automated daily cron (`0 0 * * *`) dispatching individual `Letters::DeliverLetterJob` workers with exponential/polynomial retry backoff.
   - `CleanupExpiredTokensJob`: Automated hourly cron (`0 * * * *`) purging spent and expired tokens.
   - `rake letters:deliver`: Standalone CLI delivery trigger.

For detailed sequence diagrams, database schemas, and transactional boundary details:
👉 **[Backend Architecture & System Design (docs/architecture.md)](docs/architecture.md)**

---

## 📡 REST API Endpoints (`/api/v1`)

| Method   | Endpoint                                 | Description                                                             |
| -------- | ---------------------------------------- | ----------------------------------------------------------------------- |
| `GET`    | `/livez`                                 | Lightweight process liveness probe                                      |
| `GET`    | `/readyz`                                | Readiness healthcheck (verifies DB, migrations, GoodJob)                |
| `GET`    | `/api/v1/ping`                           | Timestamp and status diagnostic                                         |
| `GET`    | `/api-docs`                              | Interactive Swagger UI API documentation                                |
| `GET`    | `/api-docs/v1/swagger.yaml`              | OpenAPI 3.0.3 specification document                                    |
| `GET`    | `/api/v1/letters`                        | Paginated user capsule timeline (filters: `status`, `page`, `per_page`)   |
| `POST`   | `/api/v1/letters`                        | Create a new capsule (`stamp_slug`, `special_date_slug`, answers, emotions) |
| `GET`    | `/api/v1/letters/:id`                    | Fetch a single letter's details                                           |
| `PATCH`  | `/api/v1/letters/:id`                    | Add or update a post-delivery note on an unlocked capsule                 |
| `DELETE` | `/api/v1/letters/:id`                    | Permanently delete an archived capsule                                    |
| `POST`   | `/api/v1/letters/:letter_id/predictions` | Update reality comparisons and reveal emotions                            |
| `POST`   | `/api/v1/letters/:id/archive`            | Move capsule to archive                                                   |
| `POST`   | `/api/v1/letters/:id/restore`            | Restore capsule from archive                                              |
| `GET`    | `/api/v1/stamps`                         | List stamp catalog (search `q`, `category`, `status`, pagination)         |
| `GET`    | `/api/v1/stamps/:slug`                   | Fetch a single stamp with raw vector SVG                                  |
| `GET`    | `/api/v1/stamp_categories`               | List active stamp categories ordered by position                          |
| `GET`    | `/api/v1/inspirations`                   | List writing inspirations (search `q`/`text`, `status`, pagination)       |
| `GET`    | `/api/v1/inspirations/:slug`             | Fetch a single writing inspiration by slug                                |
| `GET`    | `/api/v1/special_dates`                  | List special dates catalog (`country`, `category`, `q`, `year`, paging)   |
| `GET`    | `/api/v1/special_dates/upcoming`         | List upcoming special dates ordered by next occurrence and position       |
| `GET`    | `/api/v1/special_dates/:slug`            | Fetch a single special date with its active prompt questions              |
| `POST`   | `/api/v1/sessions`                       | Authenticate with email/password or request a passwordless magic link     |
| `GET`    | `/api/v1/sessions/:token`                | Authenticate magic link token and start session                           |
| `GET`    | `/api/v1/sessions/me`                    | Fetch currently authenticated user session                                |
| `DELETE` | `/api/v1/sessions`                       | Destroy active session and invalidate cookie                              |
| `POST`   | `/api/v1/registrations`                  | Register a new account with email and password                            |
| `POST`   | `/api/v1/password_resets`                | Request a password reset email                                            |
| `PATCH`  | `/api/v1/password_resets/:token`         | Complete password reset with a valid reset token                          |
| `POST`   | `/api/v1/oauth_authorizations`           | Start an OAuth 2.0 authorization flow (Google / Facebook)                 |
| `POST`   | `/api/v1/oauth_callbacks`                | Complete an OAuth 2.0 callback and issue a session                        |
| `PATCH`  | `/api/v1/account`                        | Request email change confirmation                                         |
| `DELETE` | `/api/v1/account`                        | Purge entire user account and related records                             |
| `GET`    | `/api/v1/account/confirm_email`          | Confirm email change token                                                |
| `PATCH`  | `/api/v1/account/password`               | Set or update the authenticated user's password                           |
| `GET`    | `/api/v1/account/identities`             | List linked OAuth identities for the current account                      |
| `POST`   | `/api/v1/account/identities`             | Link a new OAuth provider identity to the current account                 |
| `DELETE` | `/api/v1/account/identities/:provider`   | Unlink an OAuth provider identity from the current account                |

---

## 🛠️ Prerequisites & Stack

- **Ruby**: `4.0.10` (with Rails `8.1.x`)
- **Database**: PostgreSQL (`17-alpine`)
- **Queue Adapter**: GoodJob (database-backed Active Job)
- **Mailer**: Resend (`resend` gem) / Mailpit (local development)
- **Product Analytics**: PostHog (`posthog-ruby`)
- **Error Monitoring**: GlitchTip / Sentry (`sentry-ruby`, `sentry-rails`)
- **API Spec**: Rswag (OpenAPI 3.0.3)

---

## 🚀 Getting Started

### 1. Clone & Setup

```bash
git clone https://github.com/your-username/time_echo.git
cd time_echo
bundle install
```

### 2. Database Configuration

Ensure PostgreSQL is running locally. Set environment variables in `.env` if using custom credentials:

- `DATABASE_HOST` (default: `localhost`)
- `DATABASE_PORT` (default: `5432`)
- `DATABASE_USERNAME` (default: `postgres`)
- `DATABASE_PASSWORD` (default: `postgres`)

Initialize the database schema:

```bash
bin/rails db:prepare
```

### 3. Seed Demo Data

Populate the database with sample letters, predictions, emotional baselines, and stamp categories:

```bash
bin/rails db:seed
```

### 4. Run the Server

```bash
bin/rails server -p 3000
```

The API will be accessible at `http://localhost:3000`. Explore endpoints at `http://localhost:3000/api-docs`.

---

## 🐳 Running Supporting Services with Docker

TimeEcho includes a `docker-compose.yml` for local infrastructure and a `Dockerfile` for containerized deployments.

### Start Local Infrastructure

```bash
docker compose up -d
```

Services started:

- `db`: PostgreSQL 17 (port `5432`) — hosts `time_echo_development`
- `mailpit`: Local SMTP server (port `1025`) and web UI (`http://localhost:8025`)

Copy `.env.example` to `.env` to configure environment variables:

```bash
cp .env.example .env
```

---

## 🧪 Testing & Code Quality

TimeEcho has a comprehensive Minitest test suite covering controllers, models, services, forms, queries, policies, jobs, and mailers:

```bash
bundle exec rails test
```

Generate test coverage with SimpleCov:

```bash
COVERAGE=true bundle exec rails test
```

Run linting and static security analysis:

```bash
bundle exec rubocop -a
bundle exec brakeman --no-pager -q
bundle exec bundler-audit check
```

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
