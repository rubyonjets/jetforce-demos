# Deploy Phoenix to Amazon ECS on Fargate

<a href="https://jetforce.run/">
  <img src="https://img.boltops.com/tools/jetforce/brand/deploy-with-jetforce.png"
       alt="Deploy with Jetforce" width="164" height="48">
</a>

Route an HTTP request through Phoenix and Bandit.
The app listens on port 8080 inside the container.

## Try it locally

    docker build -t phoenix-demo .
    docker run --rm -p 127.0.0.1:8080:8080 phoenix-demo

Open [localhost:8080](http://localhost:8080/) and look for
`Hello from Phoenix!` in the text response. Press Ctrl+C to stop the server.

## Deploy

Start Docker, [install Jetforce](https://jetforce.run/docs#install) and check
your development AWS account and region before deploying.

    jetforce info
    jetforce deploy

Open the printed URL. Change the greeting in `lib/demo.ex`
and run `jetforce deploy` again. Run `jetforce delete` in this directory
with the same AWS profile and region when you’re done.

[Deploy walkthrough](https://jetforce.run/deploy/phoenix)
