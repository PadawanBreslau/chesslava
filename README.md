# Chesslava

Run `bin/rails db:prepare` to set up the PostgreSQL database and `bundle exec rspec`
to run the catalog and authentication specs.

Accounts and administrators sign in at `/accounts/sign_in` and
`/administrators/sign_in`; both must be provisioned by a trusted operator because
neither role has public registration. Both roles are locked for one hour after
three failed sign-in attempts.

Use `position.direct_categories` for direct assignments and `position.subcategories`
for subcategory assignments. `position.categories` returns the combined set without
duplicates; `category.positions` likewise includes positions assigned through its
subcategories.

Use `PositionsQuery.call(level:, category:, subcategory:)` to search positions by
taxonomy. Filters accept records or IDs and can be combined.
