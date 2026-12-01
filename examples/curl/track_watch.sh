#!/usr/bin/env bash
# Track a Watch – cURL example
# Usage: WATCHLOG_API_KEY=your-key bash track_watch.sh
set -euo pipefail

curl -sS --fail-with-body -X POST "https://www.watchlog.dev/api/v1/products" \
  -H "Authorization: Bearer ${WATCHLOG_API_KEY}" \
  -H "Content-Type: application/json" \
  --data '{"product": "126610LN", "marketplace": "com", "wait": true}'
