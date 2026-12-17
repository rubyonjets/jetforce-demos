Rails.application.routes.draw do
  root "demo_runs#health"
  get "up", to: "demo_runs#health"
  get "assets/version.json", to: "assets#version"
  resources :runs, controller: "demo_runs", only: [:create, :show]
end
