# Next.js on ECS with Jetforce

<a href="https://jetforce.run/">
  <img src="https://jetforce.run/brand/deploy-with-jetforce.png"
       alt="Deploy with Jetforce" width="164" height="48">
</a>

Deploy this Next.js App Router demo to Amazon ECS on Fargate. The app serves
a rendered page, a JSON health endpoint, and a static file. Jetforce builds
the image with Buildpacks. [ECS quickstart](https://dev.jetforce.run/docs/ecs)

## Deploy to ECS

Install Jetforce, start Docker, and choose a development AWS profile and region.
If your region has a default VPC with public subnets in two Availability
Zones, skip the network setup. For an existing custom VPC, copy the example
from this directory.

    cp jetforce/dev.yml.example jetforce/dev.yml

Set `network.vpc_name` and `network.load_balancer_subnet_names` in
`jetforce/dev.yml` to the AWS `Name` tags for your VPC and public subnets in
at least two Availability Zones. To use HTTPS, set `services.web.domain` to
a hostname in an existing public Route 53 hosted zone in the same AWS account.

Render the template locally to check the configuration. Then check your AWS
target before deploying.

    export AWS_PROFILE=dev
    export AWS_REGION=us-west-2
    jetforce template:render
    jetforce info
    jetforce deploy

Open the URL Jetforce prints. The environment defaults to `dev` and uses
the stack name `nextjs-ecs-dev`. Change the heading in `app/page.js` and run
`jetforce deploy` again to see the change at the same URL. When you're done,
run `jetforce delete` with the same profile, region, and environment.

## Run from source

    npm ci
    npm run dev

Open `http://localhost:3000/`.

## What you get

| Path | Response |
| --- | --- |
| `/` | A Next.js page rendered on every request |
| `/api/health` | JSON health response for the load balancer |
| `/jetforce.txt` | A static text file |

[Deploy walkthrough](https://jetforce.run/deploy/nextjs)
