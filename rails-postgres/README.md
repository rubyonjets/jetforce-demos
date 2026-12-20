# Rails, PostgreSQL and a worker on Fargate

<a href="https://jetforce.run/">
  <img src="https://img.boltops.com/tools/jetforce/brand/deploy-with-jetforce.png"
       alt="Deploy with Jetforce" width="164" height="48">
</a>

The Procfile starts Rails with `RAILS_ENV=production` and `RACK_ENV=production`.
Use `JETFORCE_ENV=dev` or `JETFORCE_ENV=prod` to choose the deployment.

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

To exercise the release images too, install the Buildpacks `pack` CLI and
cache these images for your machine's architecture.

    docker pull heroku/builder:24
    docker pull heroku/heroku:24
    docker pull caddy:latest
    ruby test/preview.rb --pack

This builds twice, runs Puma and Solid Queue in separate containers from
each image and checks their logs. Caddy terminates HTTPS on loopback.
The migration hook still runs on your machine. The check removes its
release images and build caches, leaving the downloaded images in place.

## Prepare a development environment

Select an AWS development profile and region. Create an empty, dedicated
PostgreSQL database reachable from the ECS tasks and the machine running
the release hook. Allow the tasks to connect using the network rules for
that database. Use your provider's TLS verification settings.

Set `services.web.domain` in jetforce/dev.yml to a development hostname
in a public Route 53 zone in the same AWS account. Replace the sample
hostname before deploying. If you have an issued ACM certificate for this
host in the load balancer’s region, you can reuse it by setting
`services.web.load_balancer.certificate_arn`.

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

### Connect to a private database

The web service and the worker connect to PostgreSQL from different
security groups. Allow both groups to reach the database port. If you
use security group references, look for `WebTaskSecurityGroup` and
`WorkerTaskSecurityGroup` in the app stack as the first deploy starts.
Keep PostgreSQL closed to the public internet.

The migration hook runs on your machine. If it runs outside the VPC,
use a private connection such as [Session Manager port forwarding](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-sessions-start.html).
Point `MIGRATION_DATABASE_URL` at the forwarded port and keep the tunnel
open through both deploys. The web service and worker still need a
private address in `DATABASE_URL`. Give the runtime role access to the
tables and sequences created by the migration role, including new ones.

## Deploy twice

Set `MIGRATION_DATABASE_URL` privately on the deploying machine. Use a
login that owns the demo tables in the same database. Check the target
before enabling migrations. The release hook runs locally before ECS
updates and does nothing unless you set `RUN_MIGRATIONS=1`.

    RUN_MIGRATIONS=1 jetforce deploy
    jetforce ps
    jetforce ps --service worker

Set `APP_URL` to the printed HTTPS origin and supply `DEMO_TOKEN` privately
in the checker environment. Save the run ID printed by `bin/check-run`
and substitute it for `1` in the delivery check.

    bin/check-run
    bin/check-delivery direct 1 one
    jetforce logs --service web --since 1h --filter-pattern '"Completed 202"'
    jetforce logs --service worker --since 1h --filter-pattern '"Performed ProcessDemoRunJob"'

Repeat the filtered log checks after the second deploy. Jetforce shows the
latest 100 matches. Filtering first keeps frequent health checks from
pushing the first request out of the results.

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
`_add_note_to_demo_runs.rb`. Change `one` to `two` in
app/controllers/assets_controller.rb. Repeat the opt-in deploy and run
`bin/check-run` with the same URL. Run `bin/check-delivery direct 1 two`
with each run ID. Confirm both processed rows and the new column in
`demo_runs` before deleting the environment.

## Check delivery before and after CloudFront

This optional example starts with version `one`. Substitute the version
you deployed and a processed run ID from `bin/check-run`. Use the same
HTTPS origin and demo token. The check only reads existing jobs.

    bin/check-delivery direct 1 one

When testing CloudFront, add the following settings alongside `domain`
under `services.web`. Replace the sample ARN with the certificate for
your development hostname.

```yaml
cloudfront:
  enabled: true
  certificate_arn: arn:aws:acm:us-east-1:123456789012:certificate/01234567-89ab-cdef-0123-456789abcdef
  cache_paths: [/assets/version.json]
```

After deploying, wait for the hostname to point to CloudFront.

    bin/check-delivery cloudfront 1 one

The public version includes a fresh ID on every origin request. The
second GET must be a cache hit with the same ID even when the probe
cookie and query change. The same private run must return 200 with the
demo token, 401 with a wrong or missing token, then 200 again. Private
responses must carry `no-store`.

Change the public version from `one` to `two` in
app/controllers/assets_controller.rb. Deploy the changed app and refresh
`/assets/version.json` with a CloudFront invalidation or wait for the
ten-minute expiry. Check the new version.

    bin/check-delivery cloudfront 1 two

Then remove the CloudFront settings, redeploy and repeat the direct
check after DNS settles.

    bin/check-delivery direct 1 two

## Remove the services

Confirm the target is your disposable environment. Remove any external
database ingress rules that reference this stack’s task security groups
before deletion so CloudFormation can release them. After deleting the
services, check that the database still holds both processed rows.

    jetforce info
    jetforce delete
    jetforce info

Review the external database, parameters and network resources separately.
They can continue to incur AWS charges.
