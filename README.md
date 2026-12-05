# Food Hunt

Discover newly opened restaurants, warungs and cafés, and turn eating out into a game. Owners list their place with a photo, menu and directions. Hungry locals search, like, comment and **check in** to earn points, keep streaks, unlock badges and climb the leaderboard.

![Home page](docs/screenshots/home.jpg)

## Screenshots

| Restaurants | Restaurant page |
| --- | --- |
| ![Restaurant list](docs/screenshots/restaurants.jpg) | ![Restaurant page](docs/screenshots/restaurant.jpg) |

| Check-in | Food Passport |
| --- | --- |
| ![Checking in earns points](docs/screenshots/check-in.jpg) | ![Passport with level, streak and badges](docs/screenshots/passport.jpg) |

| Leaderboard | List a restaurant |
| --- | --- |
| ![Leaderboard](docs/screenshots/leaderboard.jpg) | ![New restaurant form](docs/screenshots/new-restaurant.jpg) |

| Sign in | Mobile |
| --- | --- |
| ![Sign in](docs/screenshots/sign-in.jpg) | <img src="docs/screenshots/mobile-home.jpg" alt="Home page on mobile" width="300"> |

## Features

- **Discover:** search by name or description, browse newest first, filter by state and district or by distance (near me or a neighbourhood, 1–20 km), see which districts and states have the best food on the Rankings page, see each place on an OpenStreetMap map.
- **List a restaurant:** photo upload with preview, menu items, step-by-step directions, optional map coordinates (type them or use your current location).
- **Like and comment:** likes need an account; comments are open (rate-limited).
- **Gamification:**

  | Action | Points |
  | --- | --- |
  | Check in at a restaurant | +10 |
  | First visit to that place ("New discovery") | +40 |
  | First hunter ever to check in there ("Trailblazer") | +25 |
  | Browser location within 250 m of the restaurant ("Verified") | +15 |

  - One check-in per place per day (enforced by a unique index), at most 8 a day, none at your own restaurant.
  - Levels: Snacker → Taster (100) → Foodie (300) → Hunter (700) → Legend (1500).
  - 11 badges: First Bite, Explorer, Cartographer, Warung Warrior, Mamak Master, The Regular, On Fire, Week Warrior, Trailblazer, On the Spot, Night Owl.
  - **Food Passport** (`/passport`): level progress, day streak, badges and recent stamps.
  - **Leaderboard** (`/leaderboard`): this month and all time.

## Stack

- Ruby 4.0 (see `.ruby-version`), Rails 8.1, Propshaft
- PostgreSQL in every environment
- Devise for accounts, Active Storage + libvips for photos (local disk or S3)
- No CSS or JS framework: one hand-written stylesheet and small vanilla scripts
- Leaflet 1.9 with OpenStreetMap tiles; place search by Nominatim (free, no API key)

## Setup (macOS)

```sh
brew install mise vips postgresql@17
brew services start postgresql@17
mise settings add idiomatic_version_file_enable_tools ruby
mise install

cp .env.example .env && chmod 600 .env   # then fill in DB_USERNAME / DB_PASSWORD etc.
bin/setup --skip-server                  # bundle install, create and migrate the database
bin/rails db:seed                        # optional demo data (see below)
bin/dev                                  # http://localhost:3000
```

If `ruby -v` doesn't print 4.0.x in this folder, activate mise once: `echo 'eval "$(mise activate zsh)"' >> ~/.zshrc`.

## Configuration

All settings and secrets come from environment variables. In development they are read from `.env`; on a server, use `.env` or the host's environment. [.env.example](.env.example) lists every variable:

| Variable | Purpose |
| --- | --- |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD`, `DB_SSLMODE` | PostgreSQL connection. The test database is `<DB_NAME>_test` unless `DB_TEST_NAME` is set. |
| `DATABASE_URL` | Optional; overrides the `DB_*` values |
| `ACTIVE_STORAGE_SERVICE` | `local` (disk) or `amazon` (S3) |
| `S3_BUCKET`, `S3_REGION`, `S3_ACCESS_KEY_ID`, `S3_SECRET_ACCESS_KEY` | S3 storage for photos |
| `RAILS_MASTER_KEY` or `SECRET_KEY_BASE` | Production secret key |
| `APP_HOST` / `APP_HOSTS` | Host(s) the app answers to in production; also used in email links |
| `SEED_USER_PASSWORD` | Password for the demo users created by the seeds |

### Keeping `.env` private on a server

- `.env` is git-ignored and lives in the app root, outside `public/`, so Rails never serves it. A test checks that `/.env`, `/.git/config` and `/config/*` return 404.
- Point your web server's document root (nginx `root`, Apache `DocumentRoot`) at `public/`, never at the app root.
- Restrict the file to the user that runs the app: `chmod 600 .env`.

## Demo data

```sh
bin/rails db:seed                          # 150 restaurants, 20 users, check-ins, comments, likes
SEED_RESTAURANTS=379 bin/rails db:seed     # every restaurant in the dataset
bin/rails db:seed:replant                  # wipe and seed again
SEED_REFRESH_PHOTOS=1 bin/rails db:seed    # re-pick dish photos for seeded restaurants
```

- **Restaurants:** 379 real places around Seri Kembangan, Serdang, Puchong, Cyberjaya and Putrajaya, taken from [OpenStreetMap](https://www.openstreetmap.org/copyright) (© OpenStreetMap contributors, ODbL) and stored in [db/seeds/restaurants.json](db/seeds/restaurants.json).
- **State and district:** looked up once per place with OpenStreetMap's Nominatim (`bin/rails seed_places:geocode`) and stored in the same file. New restaurants are looked up in a background job when their coordinates change.
- **Made up for the demo:** menus, descriptions, users, comments and check-ins.
- **Photos:** each restaurant shows a dish from its menu, using freely licensed photos from [Wikimedia Commons](https://commons.wikimedia.org/) stored in [db/seeds/photos](db/seeds/photos). Author and license for each are in [credits.json](db/seeds/photos/credits.json) and in the restaurant's description. `bin/rails seed_photos:fetch` downloads them again (only CC0, public domain, CC BY and CC BY-SA). Restaurants whose menu has no photo get a cover image generated with libvips.
- **Demo users:** they sign in with `<username>@example.com` (for example `aisyah_eats@example.com`) and `SEED_USER_PASSWORD`. If that variable is blank, a random password is printed once.
- **Production:** seeding refuses to run unless `SEED_ALLOW_PRODUCTION=1`.

## Security

- **Strict Content Security Policy:** nonce-only scripts, `style-src 'self'` (no inline styles anywhere), `frame-ancestors 'none'`. Only OpenStreetMap and your S3 bucket are allowed as third parties.
- **Security headers:** `Permissions-Policy` (camera, microphone, payment and so on are off; geolocation is limited to this site, for check-ins), `Cross-Origin-Opener-Policy`, `Cross-Origin-Resource-Policy` and `Referrer-Policy`.
- **Accounts:**
  - Passwords need at least 12 characters.
  - An account locks for 1 hour after 10 failed sign-ins.
  - Paranoid mode: sign-in and password-reset messages don't reveal whether an email has an account.
  - Usernames are validated and unique regardless of case.
- **Rate limits** on sign-in, sign-up, password reset, new restaurants, comments, likes and check-ins.
- **Uploads:** JPEG, PNG, WebP or GIF only (no SVG), at most 5 MB. S3 uploads are encrypted at rest and served through short-lived signed URLs.
- **Production:** HTTPS is forced, and the app only answers requests for the hosts in `APP_HOST`/`APP_HOSTS`.

## Common commands

| Task | Command |
| --- | --- |
| Start server | `bin/dev` |
| Run tests | `bin/rails test` |
| Everything CI runs (style, security, tests, seeds) | `bin/ci` |
| Security scans | `bin/brakeman` and `bin/bundler-audit` |

Emails (the "thanks for your post" message) are not sent anywhere yet: no mail server is configured.
