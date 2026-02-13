#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "==> Starting stack"
docker compose up --build -d

sleep 2

echo "==> Curl: pr-1728/operation/opId"
curl -i http://localhost:8080/pr-1728/operation/opId

echo

echo "==> Curl: pr-1729/operation/opId"
curl -i http://localhost:8080/pr-1729/operation/opId

echo

echo "==> Curl: pr-1728?x=1"
curl -i http://localhost:8080/pr-1728?x=1

echo

echo "==> Envoy logs (last 200 lines)"
docker compose logs --tail=200 envoy
