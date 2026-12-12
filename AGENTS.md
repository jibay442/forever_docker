# Instructions for AI coding assistants

This repository is the players' side of a [ForeverCore](https://github.com/blairham/ForeverCore) server for
**World of Warcraft Forever** (client 1.60.1): the account sign-up website and the launcher. The server itself
(MySQL, worldserver, bnetserver in Docker) is ForeverCore's `docker` branch, in its `docker/` folder. Read
`README.md` first; this file adds what an assistant needs to help someone set it up.

## Layout

| Path | What it is |
|---|---|
| `web/` | Website (FastAPI + Jinja): account sign-up through worldserver SOAP, status, launcher downloads, 4 languages (`web/app/i18n.py`). |
| `docker-compose.yml` | The website, joining the server's external `forever` network. `docker-compose.traefik.yml` publishes it through Traefik. |
| `k8s/` | The website in the server's kind cluster (`web.yaml`). |
| `app/` | Launcher (Tauri 2: Rust in `app/src-tauri/src`, UI in `app/ui`), 4 languages (`i18n.rs`, `ui/i18n.js`). |
| `.github/workflows/launcher.yml` | Builds and releases the launcher for Windows, Linux and macOS. |
| `docs/` | `MACOS.md` (how the macOS launcher works), screenshots. |

## Helping someone run the website

1. The ForeverCore server runs first (ForeverCore `docker/README.md`): it owns MySQL, the certificates and the
   `forever` network.
2. `cp .env.example .env`: the server's `DB_PASSWORD`, a new `SOAP_PASSWORD`, `PUBLIC_ADDRESS`, and `CERTS_DIR`
   pointing at the server's certificate folder. Then `docker compose up -d`.
3. Ports 80/443 for the website through Traefik or Dokploy (a second Dokploy compose application).

## Publishing their launcher (GitHub Actions)

Explain the steps of "Publish the launcher for your server" in `README.md`: fork (and enable Actions in it), repository **variables**
`FOREVER_CA_CERT` (text of the server's `certs/ca/forever_root_ca.crt`) and `FOREVER_SERVER_ADDRESS` (optional
`FOREVER_WEBSITE`, `FOREVER_SERVER_NAME`), then Actions > Launcher > Run workflow with a version. With the GitHub CLI:

```sh
gh variable set FOREVER_CA_CERT < ../ForeverCore/docker/certs/ca/forever_root_ca.crt
gh variable set FOREVER_SERVER_ADDRESS --body "play.example.com"
gh variable set FOREVER_WEBSITE --body "https://play.example.com"
gh workflow run launcher.yml -f version=1.0.0
```

Then `LAUNCHER_REPO=<owner>/<repo>` in this repository's `.env` so the website offers the downloads.

## Rules

- **Never** commit, upload or paste `forever_root_ca.key`, `forever.key.pem`, `.env` or passwords.
  `forever_root_ca.crt` is public and is what the launcher needs.
- Do not add Blizzard files: no game client, game data, artwork, logos or download links to the client.
- Do not suggest ways to get the WoW Forever client without access.
- Server changes (game fixes, configs, the Docker image) belong in ForeverCore, not here.
- Keep the 4 languages in sync when changing texts (FR, EN, ES, PT); `cargo test --lib` checks the Rust messages.

## Checks

```sh
docker compose --env-file .env.example config -q            # compose files
cd app/src-tauri && FOREVER_CA_CERT="$(cat ../../certs/ca/forever_root_ca.crt)" cargo test --lib
```
