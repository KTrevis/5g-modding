# Deploy the K5 relay on a Linux VPS

Use Docker Engine and Docker Compose 2.24.4 or later for the `!override` directive. Cargo downloads dependencies during the first build.

## K5 production relay

Run `./scripts/release/deploy relay` from the prepared game checkout.
The production Compose override disables both raw game listeners.
Only loopback port 8081 and the private Docker network reach the service.
Caddy terminates WSS on 443, overwrites the client IP header for rate
limiting and forwards binary streams on `/relay`. The deployment checks
a K5 lookup over public WSS. Never expose the trusted proxy listener.
Keep the worlds and activity volumes when replacing the service.

## Kanto dashboard

Use a game revision that contains the dashboard and the matching Eidos
presence client. The plain Compose service publishes HTTP on
`127.0.0.1:8081` only. Keep 8080 for updates. The aggregate history and
peaks live in the activity volume. Deploy the relay before the game client.

Point the DNS record for `k5-dashboard.nikev.fr` at the Caddy host.
The production Caddy service runs in Docker. Keep its default network
and add the relay network to the proxy service only. Start Metaxy first.

```yaml
services:
  ingest:
    networks: [default, relay]
networks:
  relay:
    external: true
    name: metaxy_default
```

Append [dashboard.Caddyfile](dashboard.Caddyfile) once to the active
Caddyfile. The site exposes aggregate statistics publicly. It uses
TLS-ALPN-01 on port 443. Validate the complete configuration before
recreating the proxy service. The production admin API is disabled.
The relay deployment does not modify Caddy or DNS.

```sh
curl -fsS http://127.0.0.1:8081/stats
docker compose config -q
docker compose exec -T ingest caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
docker compose up -d --no-deps --force-recreate ingest
docker compose exec -T ingest wget -qO- http://metaxy:8081/stats
curl -fsS https://k5-dashboard.nikev.fr/stats
```
