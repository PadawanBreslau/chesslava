# CHESSLAVA project descriptiona
This is an API, Admin Panel Website and Website for web application.

## Tech stack in use
Database is Postgress, testing done with Rspec

## Project and code guidelines
* Add new rspec for new features, don't modify old test cases
* Linter is rubucop - rubocop.yml is defined
* Don't change config/database.yml, CHANGELOG.md or config/application.rb unless I explicitly tell you to do so
* Keeps ruby methods small - try not exceeding 5-6 LoC

## Project structure
Typical Rails and Inertia architecture

## Workflow
* Never push to any branch at any cirumstance, create Pull Requests for manual merging
* If we're working with base branch X, create a PR from new branch to X

