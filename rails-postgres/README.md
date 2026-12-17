# Rails, PostgreSQL and a worker on Fargate

Queue a job through an HTTPS endpoint and watch a separate ECS service
process it. Puma and Solid Queue use the same release image. The queue
tables live alongside the demo rows in a dedicated PostgreSQL database.
You own that database independently of the Jetforce environment.

## Rehearse locally

Use Ruby 3.4, OpenSSL and a local Linux Docker engine with the
`postgres:17` image. From this directory, run the following commands.

    bundle install
    ruby test/preview.rb

The check runs two releases on loopback HTTPS. It queues a job before
starting the worker, checks the result, stops both processes, tests an
additive migration and checks the first result after restarting. It uses
a disposable copy of the app, a private PostgreSQL socket and temporary
credentials. The check removes its container and files when it finishes.

## Prepare a development environment

Select an AWS development profile and region. Create an empty, dedicated
PostgreSQL database reachable from the ECS tasks and the machine running
the release hook. Allow the tasks to connect using the network rules for
that database. Use your provider's TLS verification settings.

Set `services.web.domain` in jetforce/dev.yml to a development hostname
in a public Route 53 zone in the same AWS account. Replace the sample
hostname before deploying.

```yaml
services:
  web:
    domain: rails.dev.example.com
```

Check the account and environment before creating parameters. The example
uses the default VPC. See [ECS networking](https://jetforce.run/docs/configuration/ecs-networking)
to choose a custom VPC or private task subnets.

    export JETFORCE_ENV=dev
    aws sts get-caller-identity
    jetforce template:render
    jetforce info

Supply the three private values referenced by jetforce/env/base.ssm in
Parameter Store under `/rails-postgres/dev/`. Use a secret manager or
[Jetforce runtime variables](https://jetforce.run/docs/configuration/runtime-variables).
Keep secret files outside the build directory.

| Name | Use |
| --- | --- |
| `DATABASE_URL` | Runtime connection for both processes |
| `DEMO_TOKEN` | Random bearer token for creating and reading runs |
| `SECRET_KEY_BASE` | Rails secret shared by the two processes |

## Deploy twice

Set `MIGRATION_DATABASE_URL` privately on the deploying machine. Use a
login that owns the demo tables in the same database. Check the target
before enabling migrations. The release hook runs locally before ECS
updates and does nothing unless you set `RUN_MIGRATIONS=1`.

    RUN_MIGRATIONS=1 jetforce deploy
    jetforce ps
    jetforce ps --service worker

Set `APP_URL` to the printed HTTPS origin and supply `DEMO_TOKEN` privately
in the checker environment. Run the check once and save the run ID.

    bin/check-run
    jetforce logs --service web --since 10m
    jetforce logs --service worker --since 10m

For a second release, add an optional column in a new Rails migration.
Keep the previous version compatible while both versions serve traffic.

```ruby
class AddNoteToDemoRuns < ActiveRecord::Migration[8.1]
  def change
    add_column :demo_runs, :note, :string
  end
end
```

Save it under db/migrate with a new timestamp and the suffix
`_add_note_to_demo_runs.rb`. Repeat the opt-in deploy and run
`bin/check-run` with the same URL. Look for both processed IDs in
`demo_runs`.

## Remove the services

Confirm the target is your disposable environment. Deleting it removes
the app services. Check that the database still holds the processed rows.

    jetforce info
    jetforce delete
    jetforce info

Review the external database, parameters and network resources separately.
They can continue to incur AWS charges.
