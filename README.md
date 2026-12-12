# ForeverCoreClient

The players' side of a [ForeverCore](https://github.com/blairham/ForeverCore) server for **World of Warcraft
Forever** (client 1.60.1): an **account sign-up website** and a **launcher** for Windows, Linux and macOS.

The server itself (MySQL, worldserver, bnetserver, in Docker) is ForeverCore's `docker` branch
([`docker/README.md`](https://github.com/blairham/ForeverCore/blob/docker/docker/README.md)). The website runs next
to it; the launcher is built for it.

![In game](docs/screenshots/game.jpg)

| Launcher | Website |
|---|---|
| ![Launcher](docs/screenshots/launcher.png) | ![Website](docs/screenshots/website.png) |
| ![Launcher login](docs/screenshots/launcher-login.png) | ![Character selection](docs/screenshots/game-characters.jpg) |

## How it works

1. **The server** runs in Docker (ForeverCore): MySQL, `worldserver`, `bnetserver` (Battle.net login over TLS). The
   website from this repository runs beside it, on the same Docker network.
2. **Players create their account on the website** (open sign-up, rate limited per IP). The website asks the
   worldserver to create it, exactly like the `bnetaccount create` console command.
3. **Players download the launcher** from the website, which offers the right file for their system. On first use
   the launcher prepares the PC: it adds the server to the hosts file and trusts the server's certificate.
4. **They log in once in the launcher and click Play**. The launcher remembers them for 30 days, logs them into
   the game automatically and puts the server's key in the game client (in memory, the game files are not changed).

The launcher and the website are in English, French, Spanish and Portuguese (Latin America), following the system
or browser language.

**Requirements on the player side**: the World of Warcraft Forever client (1.60.1, installed with Battle.net) in a
build the server accepts (its `CLIENT_BUILD`).

**No Blizzard assets**: this repository contains no game client, game data, artwork or logo (only screenshots of the
game running on this server). The launcher and the website use neutral visuals drawn in CSS. The game data the
server needs is extracted from your own client.

## Run the website

The ForeverCore server must be up first: the website creates accounts through the worldserver's SOAP and reads the
auth database, both only reachable on the server's `forever` Docker network.

```sh
cp .env.example .env    # the server's DB_PASSWORD, a SOAP_PASSWORD, PUBLIC_ADDRESS, CERTS_DIR
docker compose up -d
```

`CERTS_DIR` is the server's certificate folder (next to a ForeverCore checkout: `../ForeverCore/docker/certs`); only
the public `ca/forever_root_ca.crt` is read and offered to players. The website creates its SOAP admin account on
start, once the worldserver has finished its first database import.

It listens on `127.0.0.1:8088`. To publish it on a domain with HTTPS (open ports 80 and 443):

- **Traefik**: set `SITE_DOMAIN` in `.env` (and the Traefik network/entrypoint/resolver names if yours differ), then
  ```sh
  docker compose -f docker-compose.yml -f docker-compose.traefik.yml up -d
  ```
- **Dokploy**: a second *Compose* application next to the server's, path `docker-compose.yml`, same variables as
  `.env`, then *Domains*: service **web**, port **8000**, your domain, HTTPS with Let's Encrypt.
- **kind**: [k8s/README.md](k8s/README.md).

## Publish the launcher for your server

The launcher is a [Tauri](https://tauri.app) app in `app/` (Rust + HTML/CSS/JS). It holds your server's address
and certificate, so each server publishes its own build. GitHub does it for you, no code to edit:

1. **Fork** this repository on GitHub, then open the **Actions** tab of your fork and enable the workflows
   (GitHub turns them off on forks).
2. In your fork, **Settings > Secrets and variables > Actions > Variables**, add these repository variables:

   | Variable | Value |
   |---|---|
   | `FOREVER_CA_CERT` | the whole text of the server's `certs/ca/forever_root_ca.crt` (the public certificate, **never** the `.key`) |
   | `FOREVER_SERVER_ADDRESS` | public IP or DNS name of your server (`PUBLIC_ADDRESS` in `.env`) |
   | `FOREVER_WEBSITE` | optional, `https://...` of your website (sign-up link and news in the launcher) |
   | `FOREVER_SERVER_NAME` | optional, realm name shown in the launcher (default `Forever`) |

3. **Actions > Launcher > Run workflow**, type a version (e.g. `1.0.0`) and run. About 15 minutes later the
   release **v1.0.0** holds the Windows installer, the Linux AppImage and the macOS dmg. (Pushing a `v*` tag works
   too; without a version, the builds are only kept on the run page.)
4. Point your website at it: `LAUNCHER_REPO=<you>/<fork>` in this repository's `.env` (plus `GITHUB_TOKEN` if the fork is private).
   The website then offers each visitor the right file. Other options in `.env.example`.

Players can still change the server in Settings > Server (advanced).

**Building by hand**: set the same variables in your shell (or copy the certificate to
`app/src-tauri/resources/forever_root_ca.crt`), then `cd app && npx @tauri-apps/cli@2 build`
(Linux needs `libwebkit2gtk-4.1-dev`).

The macOS launcher works differently because of Apple's protections: [docs/MACOS.md](docs/MACOS.md). It is not
signed by Apple, so players run `xattr -cr "/Applications/Forever Launcher.app"` once.

## Good to know

- **Using an AI assistant**: [AGENTS.md](AGENTS.md) explains the project and the steps to it.
- **Update the website**: `docker compose build && docker compose up -d`.

## License

GNU GPL v2.0 or later, like TrinityCore. See [LICENSE](LICENSE).

Not affiliated with or endorsed by Blizzard Entertainment. World of Warcraft is a trademark of Blizzard
Entertainment, Inc. You need your own access to the game.
