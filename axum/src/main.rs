use axum::{Json, Router, routing::get};
use serde_json::{Value, json};
use tokio::net::TcpListener;

#[tokio::main]
async fn main() -> std::io::Result<()> {
    let port = std::env::var("PORT").unwrap_or_else(|_| "8080".to_owned());
    let listener = TcpListener::bind(format!("0.0.0.0:{port}")).await?;
    let app = Router::new().route("/", get(greeting));
    axum::serve(listener, app).await
}

async fn greeting() -> Json<Value> {
    Json(json!({ "message": "Hello from Axum on Jetforce!" }))
}
