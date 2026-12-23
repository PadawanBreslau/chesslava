# Chesslava

Run `bin/rails db:prepare` to set up the PostgreSQL database and `bundle exec rspec`
to run the catalog and authentication specs.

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

For an existing database, run `bin/rails runner 'LevelCatalog.call'` after
migrating to add the canonical rating levels, including Novice, and update their bounds without
changing position assignments. New databases load these levels through the
seeds. The levels API returns inclusive `min_rating` and `max_rating` bounds,
with a `null` maximum for an open-ended level.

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

## Chess board component (gchessboard)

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
