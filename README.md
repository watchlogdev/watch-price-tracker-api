<p align="center">
  <a href="https://www.watchlog.dev"><img src="images/banner.png" alt="Watch Price Tracker API by Watchlog" width="100%"></a>
</p>

# Watch Price Tracker API

[![Get API key](https://img.shields.io/badge/Watchlog-Get%20an%20API%20key-111827)](https://www.watchlog.dev/signup) [![API docs](https://img.shields.io/badge/Docs-API%20reference-0EA5E9)](https://www.watchlog.dev/docs) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

The **Watchlog Watch Price Tracker API** manages a watchlist of watches: add a reference number or a listing, get each one checked on schedule, then read, change, re-check or remove it.

- **Track a Watch** — Adds a watch to your watchlist: a model by its reference number (126610LN), priced at the lowest asking price among the current listings that match its filters, with how many there are as stock; or one listing by its id (id49860660) or its link, priced at its asking price until it's sold.
- **List Tracked Watches** — Your watchlist, newest first, with each product's latest state and its recent prices (trend).
- **Get a Tracked Watch** — The product's latest state and every price read of the period, oldest first.
- **Change Alerts and Checks** — Target price, drop alerts, check interval, or pause.
- **Check the Price Now** — Asks for a check right away (1 credit), at most once per 5 minutes; earlier calls return the product unchanged.
- **Stop Tracking a Watch** — Removes the product and its price history.
- **Plan and Remaining Credits** — Your plan, the credits left (monthly allowance and packs), how many products you track and the credits they use per month, the credits each alert email costs, the days of history you can read, and the API and MCP requests made this month out of the plan's.

Use it for watch price monitoring, dealer stock sourcing, collection valuation and investment dashboards.

| Endpoint | Request | Cost |
|---|---|---|
| [Track a Watch](#track-a-watch) | `POST /products` | 1 credit per price check |
| [List Tracked Watches](#list-tracked-watches) | `GET /products` | No credit |
| [Get a Tracked Watch](#get-a-tracked-watch) | `GET /products/{id}` | No credit |
| [Change Alerts and Checks](#change-alerts-and-checks) | `PATCH /products/{id}` | No credit |
| [Check the Price Now](#check-the-price-now) | `POST /products/{id}/check` | 1 credit |
| [Stop Tracking a Watch](#stop-tracking-a-watch) | `DELETE /products/{id}` | No credit |
| [Plan and Remaining Credits](#plan-and-remaining-credits) | `GET /account` | No credit |

## Table of contents

- [How it works](#how-it-works)
- [Track a Watch](#track-a-watch)
- [List Tracked Watches](#list-tracked-watches)
- [Get a Tracked Watch](#get-a-tracked-watch)
- [Change Alerts and Checks](#change-alerts-and-checks)
- [Check the Price Now](#check-the-price-now)
- [Stop Tracking a Watch](#stop-tracking-a-watch)
- [Plan and Remaining Credits](#plan-and-remaining-credits)
- [Code examples in other languages](#code-examples-in-other-languages)
- [Use cases](#use-cases)
- [Why Watchlog?](#why-watchlog)
- [FAQ](#faq)
- [Official SDKs](#official-sdks)
- [Related repositories](#related-repositories)
- [Support](#support)

## How it works

1. **[Create a Watchlog account](https://www.watchlog.dev/signup)** and copy your API key from [your account](https://www.watchlog.dev/app#api).
2. **Call `https://www.watchlog.dev/api/v1`** with the header `Authorization: Bearer YOUR_API_KEY`.
3. **Use the result** in your app, or let Watchlog email you when a price moves.

```bash
export WATCHLOG_API_KEY="your-api-key"
pip install requests        # Python
# TypeScript: Node.js 18+ (native fetch), run with `npx tsx file.ts`
```

## Track a Watch

Adds a watch to your watchlist: a model by its reference number (126610LN), priced at the lowest asking price among the current listings that match its filters, with how many there are as stock; or one listing by its id (id49860660) or its link, priced at its asking price until it's sold. A model can be narrowed to a condition (new: new or unworn; used: pre-owned) and to where its sellers are (a region: europe, north-america, asia-pacific, middle-east; or one country: us, de, it, uk, fr, ch, es, nl, be, at, pl, jp, hk, sg, ae, ca, au), written after its reference with colons, condition first: 126610LN:new, 126610LN:used:europe, 5711/1A-010:de. Prices differ between new and pre-owned watches, and between regions (taxes, import duties, shipping), so a filtered model compares like with like. Each combination is its own watch, with its own price and history; a listing takes no filters. The first check runs in the background within seconds (checking is true until then): poll GET /products/{id}, or send wait: true to get the answer once it's done (up to 45 seconds). Each price check of a tracked product costs 1 credit; a product checked daily uses about 30 credits a month. Each alert email costs 60 credits on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business; without enough credits, the alert isn't sent. Without credits the product is added and its first check waits. What the watch market answers shows on the product (last_error), never as an error here. Adding a product you already track returns it unchanged, with status 200.

`POST https://www.watchlog.dev/api/v1/products` · **1 credit per price check** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `product` | body | string | ✅ | Reference number (126610LN), with its filters if any (126610LN:used:europe), listing id (id49860660) or listing link |
| `marketplace` | body | string (`com`, `eu`, `co.uk`) | — | Currency of the prices: com (USD), eu (EUR), co.uk (GBP) |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `wait` | body | boolean | — | Answer once the first check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.watchlog.dev/api/v1/products",
    headers=HEADERS,
    json={'product': '126610LN', 'marketplace': 'com', 'wait': True},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type TrackAWatch = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products", {
  method: "POST",
  headers,
  body: JSON.stringify({
  "product": "126610LN",
  "marketplace": "com",
  "wait": true
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as TrackAWatch;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## List Tracked Watches

Your watchlist, newest first, with each product's latest state and its recent prices (trend). Filter with watch_id (and marketplace) to know if a product is tracked, or with filter to get the same lists as the app's tabs.

`GET https://www.watchlog.dev/api/v1/products` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `watch_id` | query | string | — | Only this reference |
| `marketplace` | query | string (`com`, `eu`, `co.uk`) | — | Only watches priced in this currency |
| `filter` | query | string (`all`, `drops`, `target`, `out_of_stock`, `attention`, `paused`) | — | Only the products of one of the app's watchlist filters. all: Every tracked product (default). drops: Cheaper now than when the product was added. target: At or below its target price. out_of_stock: No offer at the last … |
| `page` | query | integer | — | Page number |
| `limit` | query | integer | — | Products per page |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.watchlog.dev/api/v1/products",
    headers=HEADERS,
    params={
        "filter": "drops",
        "limit": "20",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ListTrackedWatches = {
  products?: {
    product_id?: string;
    watch_id?: string;
    marketplace?: string;
    url?: string;
    title?: string;
    image?: string;
    brand?: string;
    currency?: string;
    price?: number;
    first_price?: number;
    lowest_price?: number;
    highest_price?: number;
    in_stock?: boolean;
    stock?: string;
    coupon?: string;
    seller?: string;
    best_sellers_rank?: string;
    target_price?: number;
    alert_on_drop?: boolean;
    alerts_paused?: boolean;
    interval_minutes?: number;
    status?: string;
    pause_reason?: string;
    last_error?: string;
    found_on?: string[];
    [key: string]: unknown;
  }[];
  total?: number;
  page?: number;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "filter": "drops",
  "limit": "20",
});

const response = await fetch(`https://www.watchlog.dev/api/v1/products?${params}`, { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ListTrackedWatches;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "products": [
    {
      "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
      "watch_id": "126610LN",
      "marketplace": "com",
      "url": "https://www.watchlog.dev/go/126610LN",
      "title": "Rolex Submariner Date 126610LN",
      "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
      "brand": "Rolex",
      "currency": "USD",
      "price": 14100,
      "first_price": 14950,
      "lowest_price": 13900,
      "highest_price": 14950,
      "in_stock": true,
      "stock": "42 listings",
      "coupon": null,
      "seller": "example",
      "best_sellers_rank": null,
      "target_price": 13500,
      "alert_on_drop": true,
      "alerts_paused": false,
      "interval_minutes": 1440,
      "status": "active",
      "pause_reason": null,
      "last_error": null,
      "found_on": []
    }
  ],
  "total": 1,
  "page": 1
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `products[]` | object[] |  |
| `products[].product_id` | string | Id of this watchlist entry |
| `products[].watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `products[].marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `products[].url` | string | Link to the watch's listings (a model) or to the listing |
| `products[].title` | string | null until the first check |
| `products[].image` | string | Main product image |
| `products[].brand` | string | Watch brand |
| `products[].currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `products[].price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `products[].first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `products[].lowest_price` | number | Lowest price seen |
| `products[].highest_price` | number | Highest price seen |
| `products[].in_stock` | boolean | null until the first check |
| `products[].stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `products[].coupon` | string | Always null: listings have no coupons |
| `products[].seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `products[].best_sellers_rank` | string | Always null for watches |
| `products[].target_price` | number | Alert threshold |
| `products[].alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `products[].alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `products[].interval_minutes` | integer | Minutes between two checks |
| `products[].status` | string | Paused products aren't checked |
| `products[].pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `products[].last_error` | string | Why the last check didn't go through, if it didn't |

## Get a Tracked Watch

The product's latest state and every price read of the period, oldest first. The history covers every read of this reference on this marketplace, including those made before you added it, so a product added today can come with months of prices; created_at says when you added it. A history of more than 5000 points is thinned evenly, keeping its first and last point. The free plan reads the last 30 days: history_limited says when the period asked for was cut.

`GET https://www.watchlog.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `days` | query | integer | — | History period in days. The free plan reads the last 30: history_days says which period was returned. |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    params={
        "days": "30",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type GetATrackedWatch = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "days": "30",
});

const response = await fetch(`https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30?${params}`, { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as GetATrackedWatch;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Change Alerts and Checks

Target price, drop alerts, check interval, or pause. Send only what changes. On the free plan, alerts (price drop, back on the market, target price) email for the first 5 products added among the active ones with an alert set; the others stay tracked, without emails (alerts_paused: true), until one of those has its alert turned off or is paused. A plan or a credit pack alerts on every product. alert_on_drop and target_price can be set on any product either way.

`PATCH https://www.watchlog.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `target_price` | body | number | — | Email the owner when the price goes at or below this amount (on the free plan, for the first 5 products with an alert). null removes it. |
| `interval_minutes` | body | integer (`5`, `30`, `60`, `360`, `720`, `1440`) | — | Minutes between two checks (1440 = daily). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business. |
| `alert_on_drop` | body | boolean | — | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `paused` | body | boolean | — | Stop checking (and charging) for now; false resumes, unless our team paused it (paused_by_team) |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.patch(
    "https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    json={'target_price': 13800, 'interval_minutes': 360},
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type ChangeAlertsAndChecks = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", {
  method: "PATCH",
  headers,
  body: JSON.stringify({
  "target_price": 13800,
  "interval_minutes": 360
}),
});
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as ChangeAlertsAndChecks;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Check the Price Now

Asks for a check right away (1 credit), at most once per 5 minutes; earlier calls return the product unchanged. A paused product has to be resumed first. The check runs in the background; with wait=true the answer waits for it. Read last_error if it didn't go through.

`POST https://www.watchlog.dev/api/v1/products/{id}/check` · **1 credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |
| `wait` | query | boolean | — | Answer once the check is done (up to 45 seconds). Counts as a history read (600 per hour). |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.post(
    "https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30/check",
    headers=HEADERS,
    params={
        "wait": "true",
    },
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type CheckThePriceNow = {
  product_id?: string;
  watch_id?: string;
  marketplace?: string;
  url?: string;
  title?: string;
  image?: string;
  brand?: string;
  currency?: string;
  price?: number;
  first_price?: number;
  lowest_price?: number;
  highest_price?: number;
  in_stock?: boolean;
  stock?: string;
  coupon?: string;
  seller?: string;
  best_sellers_rank?: string;
  target_price?: number;
  alert_on_drop?: boolean;
  alerts_paused?: boolean;
  interval_minutes?: number;
  status?: string;
  pause_reason?: string;
  last_error?: string;
  found_on?: string[];
  [key: string]: unknown;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const params = new URLSearchParams({
  "wait": "true",
});

const response = await fetch(`https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30/check?${params}`, { method: "POST", headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as CheckThePriceNow;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
  "watch_id": "126610LN",
  "marketplace": "com",
  "url": "https://www.watchlog.dev/go/126610LN",
  "title": "Rolex Submariner Date 126610LN",
  "image": "https://www.watchlog.dev/api/images/0123456789abcdef0123456789abcdef.jpg",
  "brand": "Rolex",
  "currency": "USD",
  "price": 14100,
  "first_price": 14950,
  "lowest_price": 13900,
  "highest_price": 14950,
  "in_stock": true,
  "stock": "42 listings",
  "coupon": null,
  "seller": "example",
  "best_sellers_rank": null,
  "target_price": 13500,
  "alert_on_drop": true,
  "alerts_paused": false,
  "interval_minutes": 1440,
  "status": "active",
  "pause_reason": null,
  "last_error": null,
  "found_on": []
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `product_id` | string | Id of this watchlist entry |
| `watch_id` | string | A watch model's reference number (126610LN), optionally followed by a condition (:new, :used) and where its sellers are (:europe, :north-america, :asia-pacific, |
| `marketplace` | string | Currency: com (USD), eu (EUR), co.uk (GBP) |
| `url` | string | Link to the watch's listings (a model) or to the listing |
| `title` | string | null until the first check |
| `image` | string | Main product image |
| `brand` | string | Watch brand |
| `currency` | string | ISO code, e.g. USD, EUR, GBP. A listing keeps its seller's currency |
| `price` | number | Latest price: a model's lowest asking price among the listings matching its filters, or the listing's; null when none has a price |
| `first_price` | number | Price at the first check. It starts over, like lowest_price and highest_price, if the price's currency changes. A price the store converted to another currency  |
| `lowest_price` | number | Lowest price seen |
| `highest_price` | number | Highest price seen |
| `in_stock` | boolean | null until the first check |
| `stock` | string | How many listings match a model ("42 listings"), or "For sale" / "Sold" for a listing |
| `coupon` | string | Always null: listings have no coupons |
| `seller` | string | Country code of the seller (US, DE, UK…): of the cheapest matching listing for a model, of the listing's seller for a listing |
| `best_sellers_rank` | string | Always null for watches |
| `target_price` | number | Alert threshold |
| `alert_on_drop` | boolean | Email when the price drops or the product is back on the market (on the free plan, for the first 5 products with an alert) |
| `alerts_paused` | boolean | true when the product has an alert set (alert_on_drop or target_price) but no email goes: past the free plan's 5 products with an alert. A plan or a credit pack |
| `interval_minutes` | integer | Minutes between two checks |
| `status` | string | Paused products aren't checked |
| `pause_reason` | string | Who paused it: user (you, resumed with paused: false) or team (our team: only we resume it, write to us; paused: false answers paused_by_team). null while activ |
| `last_error` | string | Why the last check didn't go through, if it didn't |
| `found_on` | string[] | Always empty: there is no other marketplace to find it on |

## Stop Tracking a Watch

Removes the product and its price history.

`DELETE https://www.watchlog.dev/api/v1/products/{id}` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

| Parameter | In | Type | Required | Description |
|---|---|---|---|---|
| `id` | path | string | ✅ | product_id returned when the product was added |

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.delete(
    "https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30",
    headers=HEADERS,
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type StopTrackingAWatch = {
  deleted?: boolean;
  product_id?: string;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/products/8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30", { method: "DELETE", headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as StopTrackingAWatch;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "deleted": true,
  "product_id": "8f0b3c7e-2a4d-4e51-9c1a-6d2f1b9e7a30"
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `deleted` | boolean |  |
| `product_id` | string |  |

## Plan and Remaining Credits

Your plan, the credits left (monthly allowance and packs), how many products you track and the credits they use per month, the credits each alert email costs, the days of history you can read, and the API and MCP requests made this month out of the plan's. Not counted as a request. Requests are counted per calendar month (UTC) and per minute, in the space a key works in, on its owner's plan: 200 and 30 a minute on the free plan, 5,000 and 60 with credit packs, 5,000 and 60 with Starter, 50,000 and 120 with Pro, 500,000 and 300 with Business. Over MCP, each tool call is one request. Every counted answer tells the month's quota in X-RateLimit-Limit, what's left in X-RateLimit-Remaining and when it starts again in X-RateLimit-Reset (Unix seconds). Past the month's requests, the API answers 402 api_limit until the 1st, with the plan that has more; past the minute's, 429 rate_limited with Retry-After (seconds to wait) and the minute's quota in the X-RateLimit headers. A refused request isn't counted. At most 8 requests of an account run at once. GET /account (get_account), which says how many are left, isn't counted, nor are the Chrome extension's own requests on a plan or a credit pack (they count on the free plan); its key counts like any other on the rest of the API and over MCP. The free plan reads the last 30 days of price history; a plan or a credit pack opens all of it.

`GET https://www.watchlog.dev/api/v1/account` · **No credit** · [API reference](https://www.watchlog.dev/docs)

### Request parameters

_No parameter._

### Python example

```python
import os

import requests

API_KEY = os.environ["WATCHLOG_API_KEY"]
HEADERS = {"Authorization": f"Bearer {API_KEY}"}

response = requests.get(
    "https://www.watchlog.dev/api/v1/account",
    headers=HEADERS,
    timeout=120,
)
response.raise_for_status()

data = response.json()
print(data)
```

### TypeScript example

```typescript
type PlanAndRemainingCredits = {
  plan?: string;
  plan_name?: string;
  plan_offered_until?: string;
  credits?: number;
  renews_at?: string;
  credits_refill_at?: string;
  products?: number;
  product_limit?: number;
  fastest_interval_minutes?: number;
  alert_credits?: number;
  monthly_credits?: number;
  history_days?: number;
  api_requests_used?: number;
  api_requests_limit?: number;
  api_requests_reset_at?: string;
  api_requests_per_minute?: number;
  workspace?: Record<string, unknown>;
  manage_url?: string;
};

const headers = { Authorization: `Bearer ${process.env.WATCHLOG_API_KEY!}`, "Content-Type": "application/json" };

const response = await fetch("https://www.watchlog.dev/api/v1/account", { headers });
if (!response.ok) throw new Error(`HTTP ${response.status}: ${await response.text()}`);

const data = (await response.json()) as PlanAndRemainingCredits;
console.log(data);
```

### Output example

Example response from the API reference, abridged.

```json
{
  "plan": "basic",
  "plan_name": "Starter",
  "plan_offered_until": null,
  "credits": 29588,
  "renews_at": "2026-12-01T09:12:44.000Z",
  "credits_refill_at": "2026-12-01T09:12:44.000Z",
  "products": 42,
  "product_limit": 50000,
  "fastest_interval_minutes": 60,
  "alert_credits": 10,
  "monthly_credits": 1260,
  "history_days": 730,
  "api_requests_used": 1234,
  "api_requests_limit": 5000,
  "api_requests_reset_at": "2026-12-01T00:00:00.000Z",
  "api_requests_per_minute": 60,
  "workspace": null,
  "manage_url": "https://www.watchlog.dev/app"
}
```

### Response fields

| Field | Type | Description |
|---|---|---|
| `plan` | string | Plan id. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `plan_name` | string | Display name of the plan. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `plan_offered_until` | string | When the plan ends, if our team offered it: the account then goes back to the free plan unless the plan is chosen. Null on a plan paid for and on the free plan. |
| `credits` | integer | Credits left, packs included. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `renews_at` | string | Next renewal of a subscription. Null in a team workspace for a role that doesn't see its billing (member, viewer) |
| `credits_refill_at` | string | When the monthly credits next come back: every 30 days on the free plan, at the renewal of a monthly plan, every month during a yearly one. Null for a free acco |
| `products` | integer | Tracked products |
| `product_limit` | integer | Products the plan allows |
| `fastest_interval_minutes` | integer | Shortest interval_minutes the account can choose now |
| `alert_credits` | integer | Credits each alert email costs this account, on top of the check: 60 on the free plan, 20 with credit packs, 10 on Starter, 3 on Pro, 1 on Business. Without eno |
| `monthly_credits` | integer | Credits the active products use per 30 days at their intervals |
| `history_days` | integer | Days of price history the account can read: 30 on the free plan, 730 with a plan or a credit pack |
| `api_requests_used` | integer | API and MCP requests the space made this month (UTC), refused ones left out |
| `api_requests_limit` | integer | Requests the plan allows per month: 200 on the free plan, 5,000 with credit packs, 5,000 with Starter, 50,000 with Pro, 500,000 with Business |
| `api_requests_reset_at` | string | When the month's requests start again: the 1st of next month, 00:00 UTC |
| `api_requests_per_minute` | integer | Requests the plan allows per minute: past them, 429 rate_limited |
| `workspace` | object | The team workspace the key works in (its plan, credits and products are the workspace's owner's), or null in your own space: id, name, role (owner, admin, membe |
| `manage_url` | string | Where to change plan or buy a pack |

## Code examples in other languages

Ready-to-run examples live in [`examples/`](examples); each reads your key from `WATCHLOG_API_KEY`.

| Language | `track-watch` | `list-products` | `get-product` | `update-product` | `check-product` | `delete-product` | `account` |
|---|---|---|---|---|---|---|---|
| cURL (Bash) | [track_watch.sh](examples/curl/track_watch.sh) | [list_products.sh](examples/curl/list_products.sh) | [get_product.sh](examples/curl/get_product.sh) | [update_product.sh](examples/curl/update_product.sh) | [check_product.sh](examples/curl/check_product.sh) | [delete_product.sh](examples/curl/delete_product.sh) | [account.sh](examples/curl/account.sh) |
| PHP | [track_watch.php](examples/php/track_watch.php) | [list_products.php](examples/php/list_products.php) | [get_product.php](examples/php/get_product.php) | [update_product.php](examples/php/update_product.php) | [check_product.php](examples/php/check_product.php) | [delete_product.php](examples/php/delete_product.php) | [account.php](examples/php/account.php) |
| C# | [TrackWatch.cs](examples/csharp/TrackWatch.cs) | [ListProducts.cs](examples/csharp/ListProducts.cs) | [GetProduct.cs](examples/csharp/GetProduct.cs) | [UpdateProduct.cs](examples/csharp/UpdateProduct.cs) | [CheckProduct.cs](examples/csharp/CheckProduct.cs) | [DeleteProduct.cs](examples/csharp/DeleteProduct.cs) | [Account.cs](examples/csharp/Account.cs) |
| Go | [track_watch.go](examples/go/track_watch.go) | [list_products.go](examples/go/list_products.go) | [get_product.go](examples/go/get_product.go) | [update_product.go](examples/go/update_product.go) | [check_product.go](examples/go/check_product.go) | [delete_product.go](examples/go/delete_product.go) | [account.go](examples/go/account.go) |
| Java | [TrackWatchExample.java](examples/java/TrackWatchExample.java) | [ListProductsExample.java](examples/java/ListProductsExample.java) | [GetProductExample.java](examples/java/GetProductExample.java) | [UpdateProductExample.java](examples/java/UpdateProductExample.java) | [CheckProductExample.java](examples/java/CheckProductExample.java) | [DeleteProductExample.java](examples/java/DeleteProductExample.java) | [AccountExample.java](examples/java/AccountExample.java) |
| Ruby | [track_watch.rb](examples/ruby/track_watch.rb) | [list_products.rb](examples/ruby/list_products.rb) | [get_product.rb](examples/ruby/get_product.rb) | [update_product.rb](examples/ruby/update_product.rb) | [check_product.rb](examples/ruby/check_product.rb) | [delete_product.rb](examples/ruby/delete_product.rb) | [account.rb](examples/ruby/account.rb) |
| Node.js | [track_watch.mjs](examples/nodejs/track_watch.mjs) | [list_products.mjs](examples/nodejs/list_products.mjs) | [get_product.mjs](examples/nodejs/get_product.mjs) | [update_product.mjs](examples/nodejs/update_product.mjs) | [check_product.mjs](examples/nodejs/check_product.mjs) | [delete_product.mjs](examples/nodejs/delete_product.mjs) | [account.mjs](examples/nodejs/account.mjs) |

## Use cases

- **Market monitoring** — Follow the lowest asking price of the references you buy or sell.
- **Dealer sourcing** — Spot references that got cheaper with `filter=drops`.
- **Collection value** — Keep each watch of a collection priced, new or pre-owned, in your currency.
- **Dashboards** — Feed each watch's latest price, listings count and recent prices into your tools.

## Why Watchlog?

- **Track a model or a single listing** — a reference number is priced at the lowest asking price across the market; a listing at its own asking price until it's sold.
- **Compare like with like** — narrow a reference to new or pre-owned watches and to the sellers' region or country (`126610LN:used:europe`), each with its own price history.
- **Price history for any reference** — read every price Watchlog has seen, free and without tracking the watch.
- **Alerts by email** — price drops, target prices and watches back on the market.
- **Pay for what you check** — each price check costs 1 credit (about 30 credits a month for a watch checked daily) and failed checks are refunded. Free for 50 products.
- **Use it your way** — the same API key works with the REST API, the MCP server and the Chrome extension.
- **Copy-paste examples** — Python and TypeScript in each README, 7 more languages in `examples/`.

## FAQ

### How do I authenticate?

[Create a Watchlog account](https://www.watchlog.dev/signup), copy your API key from [your account](https://www.watchlog.dev/app#api) and send it as `Authorization: Bearer YOUR_API_KEY` with every request to `https://www.watchlog.dev/api/v1`. Keys start with `wlg_`.

### How much does it cost?

`POST /products`: 1 credit per price check, `GET /products`: No credit, `GET /products/{id}`: No credit, `PATCH /products/{id}`: No credit, `POST /products/{id}/check`: 1 credit, `DELETE /products/{id}`: No credit, `GET /account`: No credit. Watchlog is free for 50 products; a product checked daily uses about 30 credits a month and failed checks are refunded. See [Watchlog pricing](https://www.watchlog.dev/pricing).

### What price does a reference number get?

The lowest asking price among the current listings that match its filters, with how many listings there are as `stock`. A listing is priced at its own asking price until it's sold.

### How do I narrow a reference?

Add the condition (`new` or `used`) and the sellers' region (`europe`, `north-america`, `asia-pacific`, `middle-east`) or country (`us`, `de`, `uk`, `ch`, `jp`…) after it, with colons and condition first: `126610LN:new`, `126610LN:used:europe`, `5711/1A-010:de`.

### How often can a watch be checked?

`interval_minutes` accepts 5, 30, 60, 360, 720 or 1440 (daily, the default). Checks faster than daily need a plan or a credit pack: every 60 minutes with a pack or Starter, 30 with Pro, 5 with Business.

### Which currencies are supported?

`marketplace` picks the currency of the prices: `com` (USD), `eu` (EUR) or `co.uk` (GBP).

### What can I track?

A watch model by its reference number (`126610LN`, `5711/1A-010`), optionally narrowed to a condition and the sellers' region (`126610LN:used:europe`), or one listing by its id (`id49860660`) or its link. Find both with `GET /search`.

### Which languages are supported?

Any language that can make an HTTP request. This README shows Python and TypeScript; the [`examples/`](examples) folder contains cURL, PHP, C#, Go, Java, Ruby and Node.js.

## Official SDKs

Use Watchlog from your own language with a typed client:

| SDK | Package | Install |
| --- | --- | --- |
| Node.js | [`@watchlogdev/sdk`](https://www.npmjs.com/package/@watchlogdev/sdk) | `npm install @watchlogdev/sdk` |
| Python | [`watchlogdev`](https://pypi.org/project/watchlogdev/) | `pip install watchlogdev` |
| Go | [`watchlog-go`](https://pkg.go.dev/github.com/watchlogdev/watchlog-go) | `go get github.com/watchlogdev/watchlog-go` |
| .NET | [`Watchlog`](https://www.nuget.org/packages/Watchlog) | `dotnet add package Watchlog` |
| Ruby | [`watchlogdev`](https://rubygems.org/gems/watchlogdev) | `gem install watchlogdev` |
| PHP | [`watchlogdev/sdk`](https://packagist.org/packages/watchlogdev/sdk) | `composer require watchlogdev/sdk` |
| Java | [`watchlog-java`](https://github.com/watchlogdev/watchlog-java) | build from source, see its README |
| CLI | [`@watchlogdev/cli`](https://www.npmjs.com/package/@watchlogdev/cli) | `npm install -g @watchlogdev/cli` |
| MCP server | [`@watchlogdev/mcp`](https://www.npmjs.com/package/@watchlogdev/mcp) | `npx -y @watchlogdev/mcp` |

## Related repositories

- [Watch Price History API](https://github.com/watchlogdev/watch-price-history-api)
- [Watch Price Alerts API](https://github.com/watchlogdev/watch-price-alerts-api)
- [Watch Search API](https://github.com/watchlogdev/watch-search-api)
- [All Watchlog repositories](https://github.com/watchlogdev)

## Support

- 📚 Read the [API reference](https://www.watchlog.dev/docs).
- ✉️ Write to [contact@watchlog.dev](mailto:contact@watchlog.dev).
- 🔑 [Get your API key](https://www.watchlog.dev/signup).

---

<p align="center">
  <a href="https://www.watchlog.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="images/logo-dark.svg">
      <img src="images/logo.svg" alt="Watchlog" height="28">
    </picture>
  </a>
  <br>
  <sub>Built by <a href="https://www.watchlog.dev">Watchlog</a>. Examples are released under the MIT license.</sub>
</p>
