// Check the Price Now – Node.js example (Node 18+, ES module)
// Usage: WATCHLOG_API_KEY=your-key node check_product.mjs

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "wait": "true",
});
const response = await fetch(`https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30/check?${params}`, { method: "POST", headers });
if (!response.ok) {
  console.error(`HTTP ${response.status}: ${await response.text()}`);
  process.exit(1);
}

console.log(JSON.stringify(await response.json(), null, 2));
