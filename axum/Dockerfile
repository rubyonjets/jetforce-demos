FROM rust:1-bookworm AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src/ src/
RUN cargo build --locked --release

FROM debian:bookworm-slim
COPY --from=build /src/target/release/axum-demo /app
ENTRYPOINT ["/app"]
