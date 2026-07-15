#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <base-url>"
  echo "Example: $0 https://your-site.netlify.app"
  exit 1
fi

BASE_URL="${1%/}"

echo "== RotarIQ smoke test =="
echo "Base URL: ${BASE_URL}"

echo
echo "[1/3] Health endpoint"
health_body="$(curl -fsS "${BASE_URL}/.netlify/functions/health")"
echo "Response: ${health_body}"

if [[ "${health_body}" != *'"ok":true'* ]]; then
  echo "FAIL: health endpoint did not report ok=true"
  exit 1
fi

if [[ "${health_body}" != *'"anthropicKeyConfigured":true'* ]]; then
  echo "FAIL: ANTHROPIC_API_KEY appears missing in deployed environment"
  exit 1
fi

echo
echo "[2/3] Chat endpoint CORS preflight"
preflight_code="$(curl -sS -o /dev/null -w "%{http_code}" -X OPTIONS "${BASE_URL}/.netlify/functions/chat")"
echo "Status: ${preflight_code}"
if [[ "${preflight_code}" != "200" ]]; then
  echo "FAIL: expected 200 from OPTIONS on chat endpoint"
  exit 1
fi

echo
echo "[3/3] Chat endpoint validation path"
validation_code="$(curl -sS -o /dev/null -w "%{http_code}" -X POST "${BASE_URL}/.netlify/functions/chat" -H "Content-Type: application/json" -d '{}')"
echo "Status: ${validation_code}"
if [[ "${validation_code}" != "400" ]]; then
  echo "FAIL: expected 400 for invalid chat payload"
  exit 1
fi

echo
echo "PASS: smoke checks succeeded"
