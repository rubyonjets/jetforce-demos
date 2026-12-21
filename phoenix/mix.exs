defmodule Demo.MixProject do
  use Mix.Project

  def project do
    [
      app: :demo,
      version: "0.1.0",
      deps: [{:phoenix, "~> 1.8"}, {:bandit, "~> 1.16"}, {:jason, "~> 1.4"}]
    ]
  end

  def application do
    [mod: {Demo.Application, []}, extra_applications: [:logger]]
  end
end
