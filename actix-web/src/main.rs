use actix_web::{App, HttpServer, get};

#[get("/")]
async fn index() -> &'static str {
    "Hello from Actix Web!"
}

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    HttpServer::new(|| App::new().service(index))
        .bind(("0.0.0.0", 8080))?
        .run()
        .await
}
