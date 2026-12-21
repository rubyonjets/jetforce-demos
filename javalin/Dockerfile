FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
COPY src/ src/
RUN mvn -B -ntp compile dependency:copy-dependencies

FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /src/target/classes/ classes/
COPY --from=build /src/target/dependency/ lib/
ENTRYPOINT ["java", "-cp", "classes:lib/*", "example.Main"]
