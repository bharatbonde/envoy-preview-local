# Envoy Preview Local

Local Docker Compose harness for Envoy Dynamic Forward Proxy (DFP) + Lua PR routing to HTTPS upstreams.

## What This Does

- Requests to `http://localhost:8080/pr-<PR>/...` are rewritten by Envoy to:
  - `https://service-a-pr-<PR>.preview.local:8443/...`
- The `/pr-<PR>` prefix is stripped from the path.
- Upstreams are HTTPS (nginx) with certs signed by a local CA that Envoy trusts.

## Prerequisites

- Docker Desktop
- `docker compose`

## Build & Run

```bash
cd /Users/bharatbonde/Agentic/envoy-preview-local

docker compose up --build -d
```

To stop:

```bash
docker compose down -v
```

## Test Requests

```bash
curl -i http://localhost:8080/pr-1728/operation/opId
curl -i http://localhost:8080/pr-1729/operation/opId
curl -i http://localhost:8080/pr-1728?x=1
```

Expected responses:

- `pr-1728 /operation/opId`
- `pr-1729 /operation/opId`
- `pr-1728 /?x=1`

## One-Command Smoke Test

```bash
./run.sh
```

This script:
- Starts the stack
- Runs the three curl tests
- Prints Envoy logs

## How It Works

- `certgen` generates:
  - `certs/ca.crt` + `certs/ca.key`
  - server certs with SAN for:
    - `service-a-pr-1728.preview.local`
    - `service-a-pr-1729.preview.local`
- `pr1728` and `pr1729` are nginx containers on 8443 with distinct responses.
- `envoy` listens on 8080 and uses DFP for dynamic DNS routing.

## Files

- `docker-compose.yml` - Compose stack
- `envoy.yaml` - Envoy listener, Lua rewrite, DFP config
- `Dockerfile.envoy` - Envoy container
- `nginx-pr-1728.conf` / `nginx-pr-1729.conf` - upstream TLS configs
- `scripts/gen-certs.sh` - local CA + server certs
- `run.sh` - build/run/test helper

## Notes

- Hostnames resolve inside the Docker network via static IPs and `extra_hosts`.
- Envoy access logs include rewritten `authority`, `host`, and `path` for verification.
