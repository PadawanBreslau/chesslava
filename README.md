# Chesslava

For local development, run `bin/rails db:prepare` to set up PostgreSQL and
`bundle exec rspec` to run the catalog and authentication specs. For production,
use the [Ubuntu VPS deployment guide](#deploy-to-an-ubuntu-2604-lts-vps) instead.

The public homepage at `/` introduces the puzzle library, links to `/positions`,
and includes an account login form. It defaults to Polish; its language switcher
changes only the homepage language, without changing saved Studio preferences.

Accounts and administrators sign in at `/accounts/sign_in` and
`/administrators/sign_in`; both must be provisioned by a trusted operator because
neither role has public registration. Both roles are locked for one hour after
three failed sign-in attempts, and sessions expire after one hour of inactivity.
The Puzzle Studio keeps **Log in**, or **Settings** and **Log out** for signed-in
accounts, visible at the bottom of the navigation.

Use **Settings** to save creator information, an optional logo, language and
notation preferences, and the Studio board palette. **Reset defaults** resets
the form; click **Save settings** to apply the reset.

Set **Interface language** in **Settings** to use English, Polish, Spanish,
German, French, or Greek. The Studio uses the saved language across pages and defaults
to English for guests. Interface labels live in `app/frontend/locales/`, with
Rails validation messages in `config/locales/studio.json`. Greek interface and
taxonomy translations are in `app/frontend/locales/el.json`.

Add taxonomy labels to `app/frontend/locales/taxonomy.json` and the Greek
translations in `app/frontend/locales/el.json` using the catalog
slug, or `category-slug/subcategory-slug` for subcategories. Untranslated
entries use their stored names. Translation does not change catalog IDs,
API responses, or user-entered content.

Run `bin/rails runner 'LevelCatalog.call'` after migrating to add the canonical
rating levels, including Novice, and update their bounds without changing
position assignments. Local development seeds also load these levels. The
levels API returns inclusive `min_rating` and `max_rating` bounds, with a `null`
maximum for an open-ended level.

After setting up the database, run `bin/rails runner 'PuzzleTaxonomyImporter.call'`
to import the six categories and their themes from `db/puzzle_taxonomy.json`.
The import adds missing categories by slug and missing subcategories by parent
and slug. It leaves existing records and position assignments untouched, so it
can be run again safely. It does not import or tag positions. The themes are
based on [Lichess puzzle themes](https://github.com/lichess-org/lila/blob/master/translation/source/puzzleTheme.xml);
game-source filters and the mixed selection are not position themes.

To import [Lichess puzzles](https://huggingface.co/datasets/Lichess/chess-puzzles),
first run the migrations and populate the levels and taxonomy as described above.
Start Redis 7+ (or Valkey 7.2+) and run Sidekiq in a separate process:

```sh
REDIS_URL=redis://localhost:6379/0 bundle exec sidekiq -C config/sidekiq.yml
```

Set `REDIS_URL` in the environment instead when it is already configured.
Sidekiq processes only the `position_imports` queue; existing Rails jobs are unaffected.

List available Rails Rake tasks with `bin/rails --tasks` (or
`bin/rake --tasks`). Run a task with `bin/rails TASK_NAME`; for example,
`bin/rails runner 'LevelCatalog.call'` updates rating levels and
`bin/rails positions:download STEPS=5` queues five import pages. Pass environment
variables before the command when needed, such as `RAILS_ENV=test bin/rails db:test:prepare`.

Run `bin/rails positions:download` to queue the import. Each job downloads up to
100 rows and queues the next page, with up to 10 retries per job. Use
`bin/rails positions:download STEPS=5` to limit the run to five page jobs (`STEP`
is an alias), or pass `OFFSET=500` to resume at a specific row. The importer skips
negative-popularity puzzles, existing puzzle IDs, and duplicate starting FENs.
Imported positions are shown after Lichess's setup move, with a playable solution,
matching catalog themes, and a level based on the puzzle rating.

Signed-in accounts can create worksheet lists from **My lists**. Choose a target
list in the puzzle library to add individual positions or a selection, or use
**Add to list** on a position page. With **No target list** selected, adding a
position opens a picker where you can choose multiple lists. Open a list to
remove positions, edit the list, or archive it. Archiving hides the list without
deleting its positions.

Studio links use list slugs and position numbers instead of UUIDs. Existing
UUID links still work. Public catalog URLs accept level and category slugs;
subcategory slug URLs include their category, for example
`/api/v1/categories/tactics/subcategories/forks/positions`. The existing
`/api/v1/subcategories/:uuid/positions` URL remains available.

Choose **Export printable** on a list to preview and download all its positions
as an A4 PDF or JPG worksheet. JPG exports with more than one page arrive as a
ZIP of page images. The export can include student name and date fields, move
lines, board coordinates, creator details and a footer note from Settings. The
optional answer key starts on its own page, and every page is numbered.

Worksheet exports need DejaVu Sans, Poppler for JPGs, and librsvg for logos
(`fonts-dejavu-core`, `poppler-utils`, and `librsvg2-bin` on Debian/Ubuntu,
included in the Docker image). Set
`WORKSHEET_FONT` to the path to `DejaVuSans.ttf` if installed elsewhere.

Use `position.direct_categories` for direct assignments and `position.subcategories`
for subcategory assignments. `position.categories` returns the combined set without
duplicates; `category.positions` likewise includes positions assigned through its
subcategories.

Use `PositionsQuery.call(level:, category:, subcategory:)` to search positions by
taxonomy. Filters accept records or IDs and can be combined.

Signed-in accounts can submit or change one 1–5-star rating per position with
`POST /api/v1/positions/:id/votes` and a `stars` parameter. Position detail
responses include anonymous votes (`id`, `stars`), while position lists return
the cached `average_vote` (null until rated). Ratings are recalculated in a
background job after changes. Pass `min_average_vote` (0–5) to any public
positions list endpoint to select rated positions strictly above that average;
unrated positions are always included.

## Chess board component (gchessboard)

On a single position page, click a numbered solution move or use the left and
right arrow keys to step through the solution. Turn on **Toggle engine** to see
the best continuations from the position currently on the board.

Engine variations use the same numbered, clickable notation. Click a variation
move to preview it, then use the playback controls or arrow keys to explore that
line without restarting analysis. Click a solution move or turn off the engine
to return to the solution. Evaluations use White's perspective: positive scores
are blue, negative scores orange, and equal scores neutral. Mate scores use `M`;
unknown scores are omitted, and bounds are marked with `≥` or `≤`.

The engine selector lists executable files in `engine/` on the Rails server.
Install only trusted UCI engines built for the server's operating system and CPU.
The bundled Stockfish binary targets x86-64 Linux. Engines that support MultiPV
can return up to three lines; other engines return their best line.

The [`gchessboard`](https://mganjoo.github.io/gchessboard/) package is installed as a
dependency. It provides a dependency-free `<g-chess-board>` web component with click,
drag and keyboard input.

Install it with `npm install` (already listed in `package.json`). To register the
component in the frontend bundle, import it once in application JS:

```js
import "gchessboard";
```

Then render a board with a FEN position, enabling interaction with the `interactive` attribute:

```html
<g-chess-board fen="start" interactive></g-chess-board>
```

In React pages, pass the FEN as an attribute (for example `<g-chess-board fen={fen} interactive />`).
Position-specific props and events are documented in the [API docs](https://mganjoo.github.io/gchessboard/api/).

## Deploy to an Ubuntu 26.04 LTS VPS

This single-server setup runs Puma, Solid Queue, and Sidekiq as the unprivileged
`chesslava` user. Nginx serves HTTPS and proxies to Puma on loopback. PostgreSQL
backs the app, cache, Solid Queue, and Action Cable; Redis is for the Sidekiq
Lichess puzzle importer only. Use your existing SSH account with `sudo` to
administer the VPS. The `chesslava` account does not need `sudo`.

### 1. Install packages and configure the firewall

```sh
sudo apt update
sudo apt upgrade
sudo apt install \
  ca-certificates curl git openssl ufw \
  build-essential pkg-config rbenv \
  libssl-dev libyaml-dev libreadline-dev zlib1g-dev libffi-dev libgmp-dev \
  postgresql postgresql-client libpq-dev redis-server \
  nginx certbot nodejs npm \
  libvips-dev fonts-dejavu-core poppler-utils librsvg2-bin

sudo adduser --disabled-password --gecos '' chesslava
sudo systemctl enable --now postgresql redis-server nginx
```

Replace `22` below if SSH uses a different port. Add the SSH rule **before**
enabling UFW, and keep your current session open while you verify a second
login. Allow the same ports in your provider's firewall. Do not expose Puma
(`3000`), PostgreSQL (`5432`), or Redis (`6379`) to the internet.

```sh
sudo ufw default deny incoming
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
sudo ufw status
```

### 2. Provision PostgreSQL and Redis

Initialize the four databases once. PostgreSQL peer authentication over the
local socket matches the Linux user to the database role. It needs no password
or changes to the application's database config.

```sh
sudo -u postgres createuser --no-superuser --no-createdb --no-createrole chesslava

for db in chesslava_production chesslava_production_cache \
          chesslava_production_queue chesslava_production_cable; do
  sudo -u postgres createdb --owner=chesslava "$db"
  sudo -u chesslava psql -h /var/run/postgresql -d "$db" \
    -c 'SELECT current_user, current_database();'
done
```

Each check should report the correct database and `current_user = chesslava`.
If socket authentication fails, locate the active `pg_hba.conf` with
`sudo -u postgres psql -Atc 'SHOW hba_file;'`. The matching `local` rule should
use `peer`, not `trust`; reload PostgreSQL if you edit it.

In `/etc/redis/redis.conf`, keep `bind 127.0.0.1 -::1` and `protected-mode yes`.
For this dedicated Sidekiq instance, set `appendonly yes` and
`maxmemory-policy noeviction`. Then verify Redis 7+ and check that neither data
service listens on a public interface:

```sh
sudo systemctl restart redis-server
redis-cli -h 127.0.0.1 ping
redis-cli -h 127.0.0.1 INFO server | grep '^redis_version:'
sudo ss -ltnp
```

### 3. Check out the app and install its locked dependencies

Use the unprivileged account. For a private repo, provision a read-only GitHub
deploy key for this repo, verify GitHub's published SSH host fingerprint, and
use `git@github.com:PadawanBreslau/chesslava.git` as the clone URL. Do not put
your personal private key or token on the server. Check out the reviewed
release or commit you want to run before installing dependencies.

```sh
sudo -iu chesslava
mkdir -p "$HOME/.rbenv/plugins"
git clone https://github.com/rbenv/ruby-build.git "$HOME/.rbenv/plugins/ruby-build"
git clone https://github.com/PadawanBreslau/chesslava.git "$HOME/app"
cd "$HOME/app"

ruby_version=$(cat "$HOME/app/.ruby-version")
rbenv install -s "${ruby_version#ruby-}"
export PATH="$HOME/.rbenv/shims:$PATH"
gem install bundler -v "$(awk '/^BUNDLED WITH$/ { getline; print $1 }' "$HOME/app/Gemfile.lock")" --no-document
rbenv rehash
bundle config set --local deployment true
bundle config set --local without 'development test'
bundle install
node --version
npm --version
exit
```

Use Node 24 LTS (or Node 22.13+). If Ubuntu's package is too old, install a
current Node 24 LTS release from [nodejs.org](https://nodejs.org/en/download)
and put its `bin` directory on the `chesslava` user's `PATH` when building
assets. Node is not needed to run Puma.

### 4. Set production secrets and initialize Rails

As the SSH administrator, install the environment template without replacing
an existing secrets file:

```sh
sudo install -d -o root -g chesslava -m 0750 /etc/chesslava
sudo test -e /etc/chesslava/app.env || \
  sudo install -o root -g chesslava -m 0640 \
    /home/chesslava/app/deploy/ubuntu/app.env.example /etc/chesslava/app.env
sudoedit /etc/chesslava/app.env
```

Set `SECRET_KEY_BASE` to the output of `openssl rand -hex 64` for a new
deployment. For a migration, keep the old deployment's effective secret so
signed data and sessions remain valid. If you use encrypted Rails credentials,
also set `RAILS_MASTER_KEY` to the matching key from your secure store. Keep
secrets out of Git and maintain a secure backup.

Build assets as `chesslava`, using the production environment:

```sh
sudo -iu chesslava
cd "$HOME/app"
export PATH="$HOME/.rbenv/shims:$PATH"
set -a
. /etc/chesslava/app.env
set +a

npm ci --include=dev
"$HOME/app/bin/rails" assets:precompile
```

**Only for a new install with four empty databases**, load the committed
schemas. Do not run `db:schema:load` on an existing or restored database.
Restore backups first when migrating an existing deployment, then proceed
directly to `db:migrate`.

```sh
# New install only:
"$HOME/app/bin/rails" db:schema:load

# New install or restored database:
"$HOME/app/bin/rails" db:migrate
"$HOME/app/bin/rails" runner 'LevelCatalog.call; PuzzleTaxonomyImporter.call'
```

Do **not** run `db:seed`, `db:setup`, `db:reset`, or `db:prepare` on the VPS.
The development seeds delete data and create demo accounts. The catalog
commands above add the required levels and taxonomy without those side effects.

For a new install, replace `admin@example.com` with your administrator's email.
The password is read from the terminal without echoing:

```sh
"$HOME/app/bin/rails" runner '
  require "io/console"
  password = IO.console.getpass("New administrator password: ")
  Administrator.create!(email: "admin@example.com", password: password, password_confirmation: password)
'
exit
```

Administrators sign in at `/administrators/sign_in`. To provision Studio users,
repeat the command with `Account` in place of `Administrator`, their email,
and their own password. Studio users sign in at `/accounts/sign_in`.

### 5. Install and start the systemd units

Review the deployment templates from the checked-out release before installing
them as root. The units use rbenv to select the Ruby version pinned in the
checkout. Keep Solid Queue in its separate unit rather than setting
`SOLID_QUEUE_IN_PUMA`.

```sh
sudo install -o root -g root -m 0644 \
  /home/chesslava/app/deploy/ubuntu/systemd/chesslava-{web,jobs,sidekiq}.service \
  /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now chesslava-web chesslava-jobs chesslava-sidekiq
sudo systemctl status chesslava-web chesslava-jobs chesslava-sidekiq --no-pager
curl -fsS http://127.0.0.1:3000/up
sudo ss -ltnp
```

Confirm Puma listens **only** on `127.0.0.1:3000` before proceeding. If a
service fails, inspect it with
`sudo journalctl -u chesslava-web -n 100 --no-pager` (substitute
`chesslava-jobs` or `chesslava-sidekiq` as needed).

### 6. Set Cloudflare DNS and issue a Let's Encrypt certificate

In Cloudflare, create an `A` record for the hostname pointing to your VPS's
public IPv4 (`@` for the apex). Set it to **DNS only** for initial issuance.
Add an `AAAA` record only if the VPS is publicly reachable on IPv6 on ports
80 and 443. Remove any stale records for the hostname.

In the SSH admin shell, set `DOMAIN` to your actual hostname (without
`https://`), and replace the example email with your certificate contact:

```sh
DOMAIN=chess.example.com
sudo install -d -m 0755 /var/www/letsencrypt
sed "s/CHESSLAVA_HOSTNAME/$DOMAIN/g" /home/chesslava/app/deploy/ubuntu/nginx/http.conf |
  sudo tee /etc/nginx/sites-available/chesslava >/dev/null
sudo ln -s /etc/nginx/sites-available/chesslava /etc/nginx/sites-enabled/chesslava
# On a dedicated VPS, disable Ubuntu's default welcome site.
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

sudo certbot certonly --webroot -w /var/www/letsencrypt \
  --cert-name "$DOMAIN" -d "$DOMAIN" --email admin@example.com --agree-tos
```

The HTTP-only config exposes the ACME challenge path but does not serve the
app. If issuance fails, verify public DNS and inbound port 80. Do not install
the HTTPS config until Certbot has issued the certificate.

### 7. Enable HTTPS and automatic renewal

Keep the `DOMAIN` value from the previous step. The final Nginx template keeps
HTTP open for ACME challenges, redirects other HTTP requests to HTTPS, and
proxies HTTPS to Puma.

```sh
sed "s/CHESSLAVA_HOSTNAME/$DOMAIN/g" /home/chesslava/app/deploy/ubuntu/nginx/https.conf |
  sudo tee /etc/nginx/sites-available/chesslava >/dev/null
sudo nginx -t && sudo systemctl reload nginx
curl -fsS --resolve "$DOMAIN:443:127.0.0.1" "https://$DOMAIN/up"

sudo install -D -o root -g root -m 0755 \
  /home/chesslava/app/deploy/ubuntu/certbot/reload-nginx \
  /etc/letsencrypt/renewal-hooks/deploy/reload-nginx
sudo systemctl enable --now certbot.timer
sudo certbot renew --dry-run --run-deploy-hooks
systemctl list-timers certbot.timer
```

You can leave Cloudflare on **DNS only**. To enable the proxy, first set
**SSL/TLS → Full (strict)**, then enable proxying for the record. Do not use
Flexible mode. Keep `/.well-known/acme-challenge/` reachable without redirects
or access challenges at Cloudflare, and don't apply “Cache Everything” rules
to dynamic or signed-in pages. Rerun the Certbot dry run after the change.

### 8. Verify, back up, and update

From outside the VPS, with `DOMAIN` set to the deployed hostname:

```sh
curl -I "http://$DOMAIN/"
curl -fsS "https://$DOMAIN/up"
curl -fsS "https://$DOMAIN/api/v1/levels"
```

Check that the homepage assets load and that each sign-in page works. To
smoke-test puzzle imports, open the production shell from step 4 and run
`"$HOME/app/bin/rails" positions:download STEPS=1`. Watch
`sudo journalctl -u chesslava-sidekiq -f` from your SSH admin shell and confirm
that positions appear in the catalog.

Back up all four PostgreSQL databases, `/home/chesslava/app/storage` (uploads),
and the production secrets. Back up Redis persistence as well if you need to
recover queued imports. Keep encrypted copies off the VPS and test restoring
them. Before an update, take a fresh backup and stop the three app services.
Check out the reviewed release, install the pinned runtimes and locked
dependencies, rebuild assets, and run `db:migrate`. Restart the services and
repeat the health checks. Do not reload schemas or run demo seeds on updates.
