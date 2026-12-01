#!/usr/bin/env bash
# Plan and Remaining Credits – cURL example
# Usage: WATCHLOG_API_KEY=your-key bash account.sh
set -euo pipefail

curl -sS --fail-with-body -G "https://www.watchlog.dev/api/v1/account" \
  -H "Authorization: Bearer ${WATCHLOG_API_KEY}"
