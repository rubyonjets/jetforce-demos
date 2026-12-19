# Deploy Spring Boot to AWS Fargate

<a href="https://jetforce.run/">
  <img src="https://img.boltops.com/tools/jetforce/brand/deploy-with-jetforce.png"
       alt="Deploy with Jetforce" width="164" height="48">
</a>

Start Docker, select your development AWS profile and region, and
[install Jetforce](https://jetforce.run/docs#install).

    jetforce info
    jetforce deploy

Open the load balancer URL and check the response. Edit the greeting in
`src/main/java/example/Application.java` and run `jetforce deploy` again. Run `jetforce delete`
from this directory with the same AWS profile and region when you're done.

[Deploy walkthrough](https://jetforce.run/deploy/spring-boot)
