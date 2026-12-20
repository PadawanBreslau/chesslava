# Chesslava

Run `bin/rails db:prepare` to set up the PostgreSQL database and `bundle exec rspec`
to run the catalog and authentication specs.

Accounts can register at `/accounts/sign_up` and sign in at `/accounts/sign_in`.
Administrators sign in at `/administrators/sign_in` and must be provisioned by a
trusted operator via the Rails console; there is no public administrator sign-up.
Both roles are locked for one hour after three failed sign-in attempts.

Use `position.direct_categories` for direct assignments and `position.subcategories`
for subcategory assignments. `position.categories` returns the combined set without
duplicates; `category.positions` likewise includes positions assigned through its
subcategories.
