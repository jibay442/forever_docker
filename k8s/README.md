# The website in the ForeverCore kind cluster

Adds the sign-up website to the kind cluster the ForeverCore server runs in (ForeverCore, branch `docker`:
`docker/k8s/README.md`). Set the server up first; the cluster already maps the website's port 8088 and mounts the
server's certificates at `/forever/certs`.

```sh
docker compose build            # produces forever-web:latest
kind load docker-image forever-web:latest --name wow-forever

kubectl --context kind-wow-forever -n forever create secret generic forever-web-secrets \
  --from-literal=SOAP_PASSWORD="$(openssl rand -hex 16)"

kubectl --context kind-wow-forever -n forever apply -f k8s/web.yaml
```

Sign up at `http://127.0.0.1:8088`. The website reads the server's `forever-env` ConfigMap (PUBLIC_ADDRESS,
REALM_NAME, …) and the server's `DB_PASSWORD` from `forever-secrets`; it creates its SOAP admin account in the
auth database on start, once the worldserver has finished its first database import.
