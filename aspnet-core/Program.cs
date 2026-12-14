var app = WebApplication.CreateBuilder(args).Build();

app.MapGet("/", () => new { message = "Hello from ASP.NET Core on Jetforce!" });

app.Run();
