// Track a Watch – Node.js example (Node 18+, ES module)
// Usage: WATCHLOG_API_KEY=your-key node track_watch.mjs

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "126610LN",
  "marketplace": "com",
  "wait": true
}),
});
if (!response.ok) {
  console.error(`HTTP ${response.status}: ${await response.text()}`);
  process.exit(1);
}

console.log(JSON.stringify(await response.json(), null, 2));
