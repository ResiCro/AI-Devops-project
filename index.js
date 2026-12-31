const express = require("express");

const app = express();
const port = process.env.PORT || 3000;

const users = [
  { id: 1, name: "Alice", email: "alice@example.com" },
  { id: 2, name: "Bob", email: "bob@example.com" },
];

app.use((req, res, next) => {
  const start = Date.now();

  res.on("finish", () => {
    const durationMs = Date.now() - start;
    console.log(
      `[${new Date().toISOString()}] ${req.method} ${req.originalUrl} ` +
        `${res.statusCode} ${durationMs}ms`,
    );
  });

  next();
});

app.get("/health", (_req, res) => {
  res.json({ status: "ok" });
});

app.get("/users", (_req, res) => {
  res.json(users);
});

if (require.main === module) {
  app.listen(port, () => {
    console.log(`Server listening on http://localhost:${port}`);
  });
}

module.exports = app;
