# Accounting Reports Database

Accounting Reports Database is a Ruby on Rails application for managing company accounting records and related reports. It stores company details, financial statements, director reports, auditor reports, users, and subscriptions.

The main UI is the Motor Admin dashboard at `/dashboard`. The app also still contains generated Rails CRUD pages for the core resources.

## What It Tracks

- Companies, including name, NIU, CGA, manager, location, regime, address, and principal activities
- Balance sheets
- Profit and loss accounts
- Cash flow statements
- Director reports
- Auditor reports
- Users and admin permissions
- Stripe-backed subscriptions

## Tech Stack

- Ruby 3.3.0
- Rails 7.0.8
- PostgreSQL
- Devise for authentication
- CanCanCan for authorization
- Motor Admin for the dashboard/admin UI
- Tailwind CSS
- Stripe
- Roo/Roo XLS for spreadsheet imports

## Requirements

- Ruby 3.3.0
- Bundler
- Node.js and npm
- PostgreSQL

## Setup

Install dependencies:

```sh
bundle install
npm install
```

Prepare the database:

```sh
bin/rails db:prepare
```

Seed the database:

```sh
bin/rails db:seed
```

The seed file imports companies from:

```text
app/assets/files/ListeContribuablesAdhérentsCGA_08-08-2023_13.42.42.xlsx
```

It also creates development users and sample financial statement records.

## Development

Run the Rails server and Tailwind watcher:

```sh
bin/dev
```

The app runs at:

```text
http://localhost:3000
```

The root path redirects to:

```text
http://localhost:3000/dashboard
```

## Default Development Users

The seed file creates these local users:

```text
admin@admin.com / Hacker@111
user@user.com / Hacker@111
```

These credentials are for local development only. Do not use them in production.

## Database

The app uses PostgreSQL. The current development database configuration expects:

```text
database: accounting_reports
username: postgres
password:
```

The test database expects:

```text
database: accounting_reports_test
username: postgres
password: postgres
```

Production reads database credentials from:

```text
POSTGRES_DB
POSTGRES_USER
POSTGRES_PASSWORD
```

## Stripe

Stripe is configured through Rails credentials:

```ruby
stripe:
  secret_key: your_secret_key
```

Edit credentials with:

```sh
bin/rails credentials:edit
```

The Stripe webhook endpoint is:

```text
POST /webhooks/stripe
```

## Authorization

Users must be authenticated to access the app.

- Authenticated users can read records.
- Admin users can create, update, and delete records.

Admin behavior is controlled by the `admin` boolean on `users`.

## Docker

The project includes a Dockerfile and Docker Compose setup.

Build and run:

```sh
docker compose up --build
```

The Compose app is exposed on:

```text
http://localhost:3003
```

The Compose file expects `RAILS_MASTER_KEY` and `DATABASE_URL` to be available in the environment.

## Tests

Run the test suite with:

```sh
bin/rails test
```

Run system tests with:

```sh
bin/rails test:system
```

## Known Issues

- Some generated controllers, forms, fixtures, and tests reference older column names that no longer match the current schema.
- Several financial statement column names contain typos or truncation from earlier migrations.
- Balance sheet, profit and loss, and cash flow totals are currently stored as fields rather than consistently calculated and validated.
- Stripe subscription handling is basic and should be reviewed before production use.
- The app currently mixes Motor Admin with generated Rails CRUD screens; decide which interface should be primary before investing heavily in UI work.
