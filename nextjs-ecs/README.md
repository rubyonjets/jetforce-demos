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
The default VPC works out of the box. To use an existing custom network,
copy the example configuration from this directory.

    cp jetforce/dev.yml.example jetforce/dev.yml

Edit `jetforce/dev.yml` to select an existing VPC and public subnets in at
least two Availability Zones. Replace the sample names with your AWS `Name`
tags. To use HTTPS, set `services.web.domain` to a hostname in an existing public
Route 53 hosted zone in the same AWS account.

    export AWS_PROFILE=dev
    export AWS_REGION=us-west-2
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
