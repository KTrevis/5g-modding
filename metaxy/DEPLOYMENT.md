# Deploy the K5 relay on a Linux VPS

Use Docker Engine and Docker Compose 2.24.4 or later for the `!override` directive. Cargo downloads dependencies during the first build.

## SSH deployment without TLS

From the root of the repository on your Mac, execute the following command with Python 3.11 or later, pip and OpenSSH installed. The `./scripts/release/deploy` menu also allows you to choose the relay or [the game updates](../updates/README.md).

```sh
./scripts/release/deploy relay
```

Enter `user@server` or an alias to your SSH configuration. OpenSSH directly manages authentication. The remote account must be able to run `docker` without sudo and have `tar`. Allow TCP port 4141 in the VPS firewall and in your hosting provider’s firewall. The script does not change any firewalls.

The script transfers the necessary local files to a temporary folder, including uncommitted changes. It builds the image and starts the Compose `metaxy` project on all IPv4 interfaces. It replaces the configuration of any existing service of the same name in this project and retains the volume `metaxy_worlds`. It removes the temporary folder, closes the SSH connection and tests the K5 protocol from your Mac. If this last test fails, the container remains in service.

To update the relay, run the same command again. To view the VPS logs, use `docker logs --tail 50 metaxy-metaxy-1`.

Example with SSH on port 2222 and relay on port 5141. The `--host` option indicates the address to be tested if it differs from the SSH target.

```sh
./scripts/release/deploy relay user@server -p 2222 --port 5141 --host game.example.org
```

In Eidos, enter the public address and port of the relay without the TLS prefix. Codes and saves travel in plaintext.

## Manual installation on the VPS

For the following commands, work from the `metaxy/` folder.

### VPS without TLS

Allow TCP port 4141 in the VPS firewall and your host. No certificate, domain or `.env` file is required.

```sh
docker compose -f compose.plain.yaml up -d --build --wait
docker compose -f compose.plain.yaml logs --tail=50 metaxy
```

Check that the log indicates `mode="plain"`. In Eidos, enter the public IP address of the VPS without prefix and the `4141` port. The server accepts only `k5-net/1`. Trades, codes and saves travel in plaintext.

This variant takes the settings of `compose.yaml` and publishes the relay on all IPv4 interfaces. To change the public port, set `METAXY_LISTEN=0.0.0.0:5141` in `.env`. Include `-f compose.plain.yaml` in every Compose command, including updates and shutdown.

### Public server with TLS

1. Point the relay’s DNS record to the VPS. Reserve TCP port 443. If it is busy, choose another port such as 8443 in both `.env` and Eidos. Allow that port through the firewall. Metaxy uses TCP directly.
2. Obtain a Let's Encrypt certificate for this name. The following commands assume that Certbot already manages the certificate on the VPS. Replace the example name and adjust the path if necessary. For first deployment, copy the configuration template.

```sh
cp .env.example .env
domain=game.example.org
sudo install -d -o root -g 10001 -m 0750 certs
sudo install -o root -g 10001 -m 0640 "/etc/letsencrypt/live/$domain/fullchain.pem" certs/fullchain.pem
sudo install -o root -g 10001 -m 0640 "/etc/letsencrypt/live/$domain/privkey.pem" certs/privkey.pem
docker compose config
docker compose up -d --build --wait
docker compose ps
docker compose logs --tail=50 metaxy
```

Check that the log indicates `mode="tls"` and that only the selected port is published. The container reads the files with group 10001. Copies avoid the symbolic links of Certbot to its archive folder. After each renewal, repeat the two copy commands and run `docker compose restart metaxy`. Automate these steps with a Certbot deployment hook if the renewals are automatic.

In Eidos with TLS support, use `tls://game.example.org` as the relay address and the selected port. Use a K5 client. No mod is required. The server rejects conventional versions of the protocol.

**Client limitation** — Mystery Gift requests and code type detection still use unencrypted TCP. They fail on the TLS port. The cooperative connection can take over for a party code.

### Local test or private network

Without `.env`, `docker compose up -d --build --wait` listens to `127.0.0.1:4141` over unencrypted TCP. For a VPN, use a `.env` file containing only `METAXY_LISTEN=10.0.0.1:4141`, with the private address of the VPS. In Eidos, enter this address without TLS prefix and port 4141. Avoid exposing this mode on the Internet. Sessions may transmit save files.

### Updating and storage

After updating the sources, restart `docker compose up -d --build --wait`. Any restart will cut the sessions in memory and invalidate their codes. Persistent worlds are kept in the Docker `worlds` volume of the project. Save this volume before a migration. Keep the same Compose project name. To stop the service, use `docker compose down` without `-v`. The `-v` option deletes the worlds.
