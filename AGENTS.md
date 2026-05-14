# AGENTS.md

## Cursor Cloud specific instructions

### Overview

This is a Ruby on Rails 8.1.2 CMS application (Korean-language) using SQLite3, Tailwind CSS v4, Hotwire (Turbo + Stimulus), and importmap (no Node.js build pipeline needed for JS).

### Running the dev server

```bash
export PATH="/usr/local/ruby-3.4/bin:$PATH"
bin/rails tailwindcss:build   # Must run before first server start
bin/rails server -b 0.0.0.0 -p 3000
```

**Important**: Tailwind CSS must be built before the server serves pages correctly. The `Procfile.dev` does NOT include a Tailwind watch/build step. Run `bin/rails tailwindcss:build` after any CSS/Tailwind changes.

### Key URLs (development)

| Page | URL |
|------|-----|
| Health check | http://localhost:3000/up |
| Main site | http://localhost:3000 |
| Admin panel | http://localhost:3000/admin |
| Admin login | http://localhost:3000/admin/login |
| Intranet | http://localhost:3000/intranet |

### Test credentials

- **Admin**: `admin@example.com` / `password123`
- **User**: `user@example.com` / `password123`

### Linting / CI

See `config/ci.rb` for the full CI pipeline. Individual commands:

- `bin/rubocop` — Ruby style checks
- `bundle exec brakeman --quiet --no-pager` — Security analysis
- `bundle exec bundler-audit check` — Gem vulnerability audit
- `bin/importmap audit` — JS dependency audit

There is **no automated test suite** (no `test/` or `spec/` directory). The CI only runs linting and security audits.

### Database

Uses SQLite3 (file-based at `storage/development.sqlite3`). No external database server needed.

- `bin/rails db:prepare` — Create and migrate
- `bin/rails db:seed` — Note: seed may fail on Post creation due to password validation when boards have `allow_edit`/`allow_delete` enabled (defaults to true). Core data (admin, users, boards, pages) still gets created.

### Ruby version

Ruby 3.4.x is installed at `/usr/local/ruby-3.4/bin`. Ensure `PATH` includes this directory. The `.ruby-version` file specifies 3.4.8 but 3.4.2+ works fine.

### Gotchas

- `tailwindcss-rails` v4 uses a standalone binary; no npm/yarn needed for CSS compilation.
- The `Procfile.dev` only starts the Rails server (no Tailwind watcher). Always run `bin/rails tailwindcss:build` after CSS changes.
- `bin/dev` uses `foreman` gem (auto-installed if missing) to run `Procfile.dev`.
- `db:seed` partial failure on Posts is non-blocking — admin/user/board/page data still gets seeded.
