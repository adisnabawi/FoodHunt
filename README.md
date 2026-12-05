# Food-Hunt

A place for new restaurants to advertise themselves. Users sign up, post a restaurant with a photo, a menu, and directions, and visitors can browse, search, like, and comment.

## Stack

- Ruby 4.0.10 (see `.ruby-version`)
- Rails 8.1, Propshaft for assets
- SQLite in development and test, PostgreSQL in production
- Devise for accounts, Active Storage + libvips for restaurant photos
- Bootstrap 3.4.1, jQuery 3.7.1, Font Awesome 4.7, and Leaflet 1.9.4 served from `public/`
- Maps: OpenStreetMap tiles, with place search by Nominatim (free, no API key)

## Setup (macOS)

```sh
brew install mise vips
mise settings add idiomatic_version_file_enable_tools ruby   # lets mise read .ruby-version
mise install                                                  # installs Ruby 4.0.10
bin/setup                                                     # bundle, create DB, start server
```

Then open http://localhost:3000.

If `ruby -v` in this folder doesn't print 4.0.x, activate mise in your shell (one time):

```sh
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
```

## Common commands

| Task | Command |
| --- | --- |
| Start server | `bin/dev` |
| Run tests | `bin/rails test` |
| Run everything CI runs (style, security, tests) | `bin/ci` |
| Security scan | `bin/brakeman` and `bin/bundler-audit` |

## Configuration

Development needs no configuration. In production, set these environment variables on the host:

| Variable | Where | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | production | PostgreSQL connection |
| `RAILS_MASTER_KEY` | production | Decrypts `config/credentials.yml.enc` (the key is in `config/master.key`, which is not committed) |
| `S3_BUCKET`, `S3_KEY`, `S3_SECRET`, `S3_REGION` | production | Where photos are stored (Active Storage, `amazon` service) |
| `APP_HOST` | production | Host used in links inside emails |

Emails (the "thanks for your post" message) are not sent anywhere yet: no mail server is configured.
