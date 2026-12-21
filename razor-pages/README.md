# Deploy Razor Pages to Amazon ECS on Fargate

<a href="https://jetforce.run/">
  <img src="https://img.boltops.com/tools/jetforce/brand/deploy-with-jetforce.png"
       alt="Deploy with Jetforce" width="164" height="48">
</a>

Render an ASP.NET Core page with Razor and .NET 10.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t razor-pages-demo .
    docker run --rm -p 127.0.0.1:8080:8080 razor-pages-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from Razor Pages!` in the HTML response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetforce](https://jetforce.run/docs#install) and check
your development AWS account and region before deploying.

    jetforce info
    jetforce deploy

Open the printed URL. Change the greeting in `Pages/Index.cshtml`
and run `jetforce deploy` again. Run `jetforce delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetforce.run/deploy/razor-pages)
