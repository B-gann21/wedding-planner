# Wedding Planner

A Rails wedding information site with guest accounts, a welcome post, an engagement photo, and calendar links.

## Setup

Install Ruby 3.2 or newer and SQLite, then run:

```sh
bundle install
bin/rails db:prepare
bin/dev
```

Open http://localhost:3000. Public registration creates guest accounts only. To create the first administrator, run `bin/rails console` and enter:

```ruby
require "io/console"
print "Administrator password (at least 12 characters): "
password = STDIN.noecho(&:gets).chomp
User.create!(email: "admin@example.com", password: password, role: :admin)
```

Replace the example email with the administrator's email. Administrators can create and manage all accounts and assign the guest, couple (bride/groom), planner, and admin roles. Couple, planner, and admin accounts can create, edit, and delete the welcome post and upload its photo. Guests can view the post and calendar links after signing in.

Enter rehearsal and wedding start and end times in UTC. Google Calendar links open a prefilled event; the Apple Calendar links download standard `.ics` files. Uploads are stored on the local filesystem by default: back up the database and `storage/`, and use persistent storage in production.

For production, set `SECRET_KEY_BASE` to a securely generated secret (`bin/rails secret`), serve through HTTPS, configure the deployment host, and run migrations and asset precompilation. Set `DATABASE_PATH` if the SQLite database should live outside `storage/`. The default login rate limit uses the Rails process-local cache; use a shared cache store when running multiple processes or hosts.

## Tests

```sh
bundle exec rspec
```
