# AutoMarket — used-car marketplace (Ruby on Rails)

A car classifieds site for the Vietnamese market. Dealers post cars; buyers search, save cars, get
price-drop emails and message sellers; dealers pay with Stripe to feature a listing; admins moderate
and see analytics.

Built as a portfolio project with the stack of a Rails product team: **Rails 8.1 · MySQL 8 · Sidekiq +
Redis · Bootstrap 5 · Hotwire · a React component · RSpec · GitHub Actions · Capistrano + Puma**.

![Home page with live React search](docs/screenshots/home-quick-search.png)

| Listing page | Dealer dashboard |
|---|---|
| ![Listing](docs/screenshots/listing.png) | ![Dealer dashboard](docs/screenshots/dealer-dashboard.png) |

## Features

| Area | What it does | Where |
|---|---|---|
| Search | Keyword, make → model, price, year, fuel, gearbox, body type, city; **"near me" / near a city within N km**; 5 sort orders; featured cars first; paginated | `ListingSearch` (form object), `ListingsController#index` |
| Listings | CRUD for dealers, up to 8 photos (JPG/PNG/WebP ≤ 5 MB), draft → published → sold, view counter, SEO-friendly `id-slug` URLs with 301 to the canonical URL | `Listing`, `ListingPhotoUploader` |
| Price history | Every price change is stored and charted; buyers who saved the car get a **price-drop email** | `PriceChange`, `PriceDropNotificationJob` |
| Saved cars | One-click save with Turbo Streams (no page reload) | `FavoritesController` |
| Inquiries | Buyer → seller message, emailed to the dealer with `Reply-To` set to the buyer | `InquiryMailer` |
| Payments | "Feature this listing" for 99.000 ₫ / 7 days via **Stripe Checkout** (test mode); webhook with signature check; idempotent confirmation | `PaymentsController`, `Webhooks::StripeController`, `Payment#mark_paid!` |
| Dealer dashboard | KPIs, inquiries per day, most viewed listings, inquiry inbox, payment history | `Dealer::DashboardController` |
| Admin | KPIs, charts (by make, avg price by body type, weekly listings, revenue), dealer leaderboard in **raw SQL**, user roles, listing moderation, Sidekiq Web UI | `Admin::*`, `TopDealersQuery` |
| JSON API | `GET /api/v1/listings` (same filters as the site, paginated), `GET /api/v1/listings/:id`, `GET /api/v1/makes` | `Api::V1::*` + Jbuilder |
| React | Live search box on the home page (debounced calls to the API) and a car-loan calculator, mounted as "islands" in server-rendered pages | `app/javascript/react` |

### How the job description maps to the code

| Requirement | In this project |
|---|---|
| Ruby on Rails (routing, controllers, views, models) | Rails 8.1, RESTful + nested routes, namespaces (`dealer`, `admin`, `api/v1`) |
| HTML5, CSS3, JavaScript ES6+, Bootstrap, responsive | Bootstrap 5 + Sass, Stimulus controllers, mobile-first layouts (collapsible filters) |
| SQL, joins, MySQL | MySQL 8, indexed schema, `joins` / `group` / `average`, a hand-written JOIN + subquery report (`app/queries/top_dealers_query.rb`), Geocoder distance in SQL |
| REST API + JSON | Versioned read-only API with pagination meta and JSON errors |
| Git, code review, CI | GitHub Actions: Brakeman, bundler-audit, RuboCop, RSpec on MySQL + Redis |
| React (nice to have) | `QuickSearch` and `LoanCalculator` components bundled with esbuild |
| Devise, CanCanCan, Pagy, Chartkick, CarrierWave + Fog-AWS, Geocoder, Lograge, Stripe | All used — see the table above; CarrierWave stores to S3 through fog-aws in production |
| Sidekiq + Redis | Mail delivery, geocoding, price-drop alerts; Redis also backs the production cache |
| RSpec, CI | 85 examples (models, form/query objects, jobs, mailers, requests, API, Stripe webhook), ~91 % line coverage |
| Capistrano + Puma | `Capfile`, `config/deploy.rb`: Puma and Sidekiq as systemd services behind Nginx |
| Performance, security, SEO, accessibility | Bullet (N+1) in development, eager loading, fragment caching, DB indexes · CanCanCan, strong params, Stripe signature verification, random upload names, Brakeman · meta/OG tags, canonical URLs, `sitemap.xml`, `robots.txt`, schema.org `Car` JSON-LD · skip link, labels, `aria-*`, focus styles, alt text |

## Architecture notes

- **Authorization** lives in one place (`app/models/ability.rb`). Controllers use `load_and_authorize_resource` /
  `authorize!`; list pages use `accessible_by`, so the same rules filter queries.
- **Search** is a form object (`ListingSearch`, ActiveModel attributes). The website and the API share it.
- **Background work** never blocks a request: geocoding (OpenStreetMap allows 1 request/second), emails and price
  alerts are ActiveJob jobs on Sidekiq. Jobs are enqueued after the transaction commits.
- **Payments**: the Stripe webhook is the source of truth. The success redirect also checks the Checkout Session
  (useful locally without a public URL); `Payment#mark_paid!` uses a row lock so whichever arrives second does nothing.
- **Logging**: Lograge writes one JSON line per request with `user_id` and IP.

## Running locally

Prerequisites: Ruby 3.3, Node 20+ with Yarn, Docker (MySQL 8, Redis 7 and Mailpit run in containers).

```bash
docker compose up -d            # MySQL :3307, Redis :6380, Mailpit :8025
cp .env.example .env
bundle install
yarn install && yarn build && yarn build:css
bin/rails db:prepare db:seed     # ~100 cars, 6 dealers, inquiries, price drops, payments
```

Start the app:

- macOS / Linux: `bin/dev` (Rails, Sidekiq, esbuild and Sass watchers via foreman).
- Windows: run each line of `Procfile.dev` in its own terminal — `ruby bin/rails server`,
  `bundle exec sidekiq -C config/sidekiq.yml`, `yarn build --watch`, `yarn watch:css`.

| URL | |
|---|---|
| http://localhost:3000 | the app |
| http://localhost:8025 | Mailpit — every email the app sends |
| http://localhost:3000/admin/sidekiq | Sidekiq dashboard (admin) |

Demo accounts (password `password123`): `admin@automarket.test`, `dealer1@automarket.test`, `buyer@automarket.test`.

**Windows note:** the `mysql2` gem needs the MariaDB client library from RubyInstaller's MSYS2:
`ridk exec pacman -S mingw-w64-ucrt-x86_64-libmariadbclient`.

### Stripe (optional)

1. Put test keys from <https://dashboard.stripe.com/test/apikeys> into `.env` (`STRIPE_SECRET_KEY`, `STRIPE_PUBLISHABLE_KEY`).
2. Forward webhooks: `stripe listen --forward-to localhost:3000/webhooks/stripe` and copy the `whsec_…` secret into
   `STRIPE_WEBHOOK_SECRET`.
3. As a dealer, open one of your cars → **Feature this car** → pay with card `4242 4242 4242 4242`.

Without keys the button explains that Stripe is not configured; everything else works.

## API

```bash
curl "http://localhost:3000/api/v1/listings?make=toyota&max_price=600000000&sort=price_asc&limit=5"
curl "http://localhost:3000/api/v1/listings?near_city=Ha%20Noi&radius_km=25"
curl "http://localhost:3000/api/v1/listings/42"
curl "http://localhost:3000/api/v1/makes"
```

```json
{
  "data": [{ "id": 21, "title": "Mazda CX-5 Sport 2025", "make": "Mazda", "model": "CX-5", "year": 2025,
             "price": 741000000, "price_formatted": "741.000.000 ₫", "city": "Ho Chi Minh City",
             "featured": true, "url": "http://localhost:3000/listings/21-mazda-cx-5-sport-2025" }],
  "meta": { "page": 1, "pages": 16, "count": 80, "limit": 5, "next_page": 2 }
}
```

Filters: `q, make, car_model_id, min_price, max_price, min_year, max_year, fuel_type, transmission, body_type,
city, near_city | lat+lng, radius_km, sort (newest | price_asc | price_desc | year_desc | mileage_asc), page, limit (≤ 50)`.

## Tests and checks

```bash
bundle exec rspec                  # coverage report in coverage/index.html
bundle exec rubocop
bundle exec brakeman --no-pager
bundle exec bundler-audit check --update
```

External services are never called from tests: Geocoder uses its test lookup, Stripe calls are stubbed, and
the webhook spec signs payloads with a test secret. CI runs the same checks (`.github/workflows/ci.yml`).

## Deployment (Capistrano + Puma)

Target: one Ubuntu VPS with Nginx, MySQL 8, Redis, rbenv, Node + Yarn, and a `deploy` user.

1. Create `/var/www/automarket/shared/.env` with production values (database, `REDIS_URL`, SMTP, Stripe, AWS S3,
   `APP_HOST`) and `shared/config/master.key`.
2. Set `REPO_URL` / `DEPLOY_HOST` (or edit `config/deploy.rb` and `config/deploy/production.rb`).
3. `bundle exec cap production puma:install sidekiq:install` once, then `bundle exec cap production deploy`.

Each deploy installs gems and node packages, builds assets, runs migrations, switches the `current` symlink and
restarts Puma (unix socket `shared/tmp/sockets/puma.sock`) and Sidekiq through systemd. Nginx proxies to the socket:

```nginx
upstream automarket { server unix:/var/www/automarket/shared/tmp/sockets/puma.sock; }
server {
  server_name automarket.example.com;
  root /var/www/automarket/current/public;
  location ^~ /assets/ { expires max; add_header Cache-Control public; }
  location / { try_files $uri @app; }
  location @app {
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto https;
    proxy_pass http://automarket;
  }
}
```
