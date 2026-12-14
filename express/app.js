const express = require("express");

const app = express();
app.get("/", (_request, response) => {
  response.json({ message: "Hello from Express on Jetforce!" });
});

app.listen(process.env.PORT || 8080, "0.0.0.0");
