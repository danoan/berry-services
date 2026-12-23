# berry-services

Docker Compose deployments of the services running on berry server. One
top-level folder per service.

## Scope

This repo holds only the deployment. Application code and Dockerfiles stay in the
application's own repo, which is used as the build context. If a deployment needs a change
in the image, make it in that repo.

Services are independent: do not share files between service folders.

## Service layout

Every service has two basic files:

- `docker-compose.yml`
- `.env`, never committed. Its committed template is `.env.example`, and the service folder
  has a `.gitignore` that excludes the real file.

Everything else depends on the project: README, scripts, data files, extra env files. Add
them only when the service needs them, and do not copy them from another service by default.

`journal-manager/` is an example of a service with accessories: wrapper scripts and separate
test and production instances. These are its own choices, not requirements for other services.

## Compose conventions

- **Configuration**: values that depend on the host (domain, folders, secrets) come from
  `.env`, not from `docker-compose.yml`.
- **Git repos**: always reference them by SSH path (`git@github.com:danoan/<repo>.git`), never
  HTTPS, including build contexts and env templates.
- **Persistent data**: bind mounts from host folders set in `.env`. Exception: `traefik/` keeps
  its certificates in a named volume.
- **Networking**: web services are reached through Traefik, so they do not publish `ports:`.
  Only services serving HTTP join the external `proxy` network
  (`${PROXY_NETWORK:-proxy}`). `traefik/` is the exception: it publishes ports 80 and 443 and
  creates that network, so it must be started before the other services.
- **Traefik labels**: host `<name>.${DOMAIN}`, entrypoint `websecure`, cert resolver
  `letsencrypt`, explicit `traefik.docker.network` (same value as the `proxy` network name)
  and `loadbalancer.server.port`.
- **Admin UIs without their own login** go behind Traefik basic auth. Double every `$` of
  the htpasswd hash in the env file.
- **Several instances of one service** (e.g. test and production), only if the service has
  them: derive router names, hostnames and image names from `COMPOSE_PROJECT_NAME`, give each
  instance its own host folders, and do not set `container_name`.

## Making changes

- Never commit a real env file (`.env`, `.env.test`, ...), and never force one in with
  `git add -f`. The root `.gitignore` excludes them in every folder. Before committing, check
  that only `*.example` env files are staged.
- Env templates contain placeholders only: no real domains, host paths, hashes or API keys.
- When a variable is added, renamed or removed, update the compose file, the env template(s)
  and the README, if there is one, together.
- Validate from the service folder with
  `docker compose --env-file .env.example config --quiet`. This needs the Compose v2 plugin,
  which may be missing on the development machine; if it is, say the change was not validated.
- Do not start, stop or deploy services unless asked.
- Commit subjects are imperative; prefix with `[<service>]` when the change touches a single
  service, e.g. `[journal-manager] Update image name`.
