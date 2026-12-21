defmodule Demo.Controller do
  use Phoenix.Controller, formats: [:html]

  def index(conn, _params), do: text(conn, "Hello from Phoenix!")
end

defmodule Demo.Router do
  use Phoenix.Router
  get("/", Demo.Controller, :index)
end

defmodule Demo.Endpoint do
  use Phoenix.Endpoint, otp_app: :demo
  plug(Demo.Router)
end

defmodule Demo.Application do
  use Application

  def start(_type, _args) do
    Supervisor.start_link([Demo.Endpoint], strategy: :one_for_one)
  end
end
