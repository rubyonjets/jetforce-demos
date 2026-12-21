import Config

config :demo, Demo.Endpoint,
  adapter: Bandit.PhoenixAdapter,
  server: true,
  http: [ip: {0, 0, 0, 0}, port: 8080]
