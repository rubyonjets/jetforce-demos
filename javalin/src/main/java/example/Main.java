package example;

import io.javalin.Javalin;

public class Main {
    public static void main(String[] args) {
        Javalin.create(config -> {
            config.routes.get("/", ctx -> ctx.result("Hello from Javalin!"));
        }).start("0.0.0.0", 8080);
    }
}
