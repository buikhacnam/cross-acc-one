import express from "express";

const app = express();
const port = Number(process.env.PORT) || 3000;

app.get("/health", (_req, res) => {
  res.status(200).json({ status: "ok" });
});

app.get("/api/hello", (_req, res) => {
  res.json({ message: "hello from cross-acc-1" });
});

app.get("/", (_req, res) => {
  res.json({ service: "cross-acc-1-api" });
});

app.listen(port, "0.0.0.0", () => {
  console.log(`listening on ${port}`);
});
