# Running the Forever server in a local kind cluster

An alternative to `docker compose up`: run the whole stack (MySQL, worldserver, bnetserver, website)
in a local [kind](https://kind.sigs.k8s.io) Kubernetes cluster. Same images, same data and certs.

## Prerequisites

- Docker/Colima, `kind`, and `kubectl`.
- The server images built locally: `docker compose build` (produces `forever-trinitycore:latest` and
  `forever-web:latest`).
- Extracted game data and your certificates on the host (as for compose):
  `./scripts/gen-certs.sh` and `docker compose run --rm extractor`.

## 1. Create the cluster

Edit the two `hostPath` lines in `kind-cluster.yaml` to point at your extracted `data/` and `certs/`
directories, then:

```sh
kind create cluster --config k8s/kind-cluster.yaml
```

This maps the game ports (1119, 8081, 8085) and the website (8088) from the host into the cluster, and
mounts your data/certs into the node at `/forever/data` and `/forever/certs` (read-only).

## 2. Load the images into the cluster

kind nodes don't see your local Docker images until you load them:

```sh
kind load docker-image forever-trinitycore:latest forever-web:latest --name wow-forever
```

## 3. Secrets, config, and deploy

```sh
kubectl --context kind-wow-forever create namespace forever

# passwords (use the same ones your compose .env has, or new random ones)
kubectl --context kind-wow-forever -n forever create secret generic forever-secrets \
  --from-literal=MYSQL_ROOT_PASSWORD="$(openssl rand -hex 16)" \
  --from-literal=DB_PASSWORD="$(openssl rand -hex 16)" \
  --from-literal=SOAP_PASSWORD="$(openssl rand -hex 16)"

# the MySQL init script and the config overrides
kubectl --context kind-wow-forever -n forever create configmap mysql-init --from-file=docker/mysql-init/01-trinity.sh
kubectl --context kind-wow-forever -n forever create configmap overrides   --from-file=overrides/

kubectl --context kind-wow-forever -n forever apply -f k8s/forever.yaml
```

The first worldserver start imports the world DB (a few minutes): watch
`kubectl --context kind-wow-forever -n forever logs -f deploy/worldserver`.

## Play

The game ports are on `127.0.0.1` (1119/8081/8085), same as compose, so the launcher works unchanged
(the hosts entry `trinity.actual.battle.net -> 127.0.0.1` and the trusted CA still apply). Sign up at
`http://127.0.0.1:8088`.

## Notes

- `forever-env` in `forever.yaml` carries the non-secret settings (CLIENT_BUILD, REALM_NAME,
  PUBLIC_ADDRESS=127.0.0.1, …); edit it there.
- The realm is marked online by the entrypoint (`update_realmlist` sets `flag=0`); if you ever see
  "No realms available", check the worldserver came up and `auth.realmlist.flag` is 0.
- Updating server code/SQL: rebuild the images from `main`, `kind load` them, and
  `kubectl rollout restart deploy/worldserver` — the updater applies new `sql/custom` files on start.
