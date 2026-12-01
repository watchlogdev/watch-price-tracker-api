#!/usr/bin/env bash
# List Tracked Watches – cURL example
# Usage: WATCHLOG_API_KEY=your-key bash list_products.sh
set -euo pipefail

curl -sS --fail-with-body -G "https://www.watchlog.dev/api/v1/products" \
  -H "Authorization: Bearer ${WATCHLOG_API_KEY}" \
  --data-urlencode filter=drops \
  --data-urlencode limit=20
