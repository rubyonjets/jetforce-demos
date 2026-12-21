FROM elixir:1.19-otp-28-slim AS build
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates build-essential
ENV MIX_ENV=prod
RUN mix local.hex --force && mix local.rebar --force
COPY mix.exs mix.lock ./
COPY config/ config/
RUN mix deps.get && mix deps.compile
COPY lib/ lib/
RUN mix release

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends libstdc++6 libssl3t64 libncurses6 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app/_build/prod/rel/demo .
ENV HOME=/tmp RELEASE_DISTRIBUTION=none RELEASE_TMP=/tmp
CMD ["bin/demo", "start"]
