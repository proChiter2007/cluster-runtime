#!/usr/bin/env bash
set -euo pipefail

: "${CONTROLLER_TOKEN:?Set CONTROLLER_TOKEN first}"
BASE_URL="${CONTROLLER_URL:-http://127.0.0.1:8080}"
AUTH="Authorization: Bearer ${CONTROLLER_TOKEN}"

request() { curl -fsS -H "$AUTH" "$@"; echo; }

echo '== Initial status =='
request "$BASE_URL/status"

echo '== Scale to 4 =='
curl -fsS -X POST -H "$AUTH" -H 'Content-Type: application/json' \
  -d '{"replicas":4}' "$BASE_URL/v1/scale"; echo
sleep 3
request "$BASE_URL/status"

echo '== Proxy request =='
request "$BASE_URL/proxy"

echo '== Scale to 1 =='
curl -fsS -X POST -H "$AUTH" -H 'Content-Type: application/json' \
  -d '{"replicas":1}' "$BASE_URL/v1/scale"; echo
sleep 3
request "$BASE_URL/status"
