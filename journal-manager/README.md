# journal-manager service

Docker deployment of [journal-manager](https://github.com/danoan/journal-manager).
It builds the journals (MkDocs) when files change and serves the static site, plus
the quick-notes API.

This repository holds only the deployment: the compose file, `.env` templates and host
scripts. The image definition (`docker/`) lives in the journal-manager repository and is
used directly as the build context. The `journal-manager` Python package is installed
inside the image from the private pip index, with public PyPI as an extra index.

## Setup

```bash
cp .env.example .env            # production
cp .env.test.example .env.test  # test instance (optional)
```

Edit the files. `.env` and `.env.test` are gitignored.

| Variable | Meaning |
|---|---|
| `COMPOSE_PROJECT_NAME` | Compose project. Also the Traefik router and host name (`<name>.${DOMAIN}`). |
| `JM_REPO_URL`, `JM_REF` | journal-manager git repo and tag or branch used as build context. |
| `JM_VERSION` | Package version installed from the pip index. |
| `PIP_INDEX_URL`, `PIP_TRUSTED_HOST` | Private pip index. Trusted host is needed for plain http. |
| `JOURNALS_FILES_DIR` | Host folder with the journals (source files). |
| `SITE_DIR` | Host folder where the built site is written. |
| `CONFIG_DIR` | Host folder with the `jm` configuration. |
| `DOMAIN`, `PROXY_NETWORK` | Traefik domain and external docker network. |

`JM_REF` and `JM_VERSION` should normally point to the same release.
Production and test use different project names, folders and hostnames, so both can
run at the same time.

## Deploying

```bash
scripts/deploy.sh production        # build and start with .env
scripts/deploy.sh test              # build and start with .env.test
scripts/deploy.sh production stop   # stop
```

To release a new version: bump the version in journal-manager, tag it, upload the
package to the pip index (`dev/deploy/deploy.sh` in that repo does this), then set
`JM_REF` and `JM_VERSION` in `.env` and run `scripts/deploy.sh production`.

## Other commands

`scripts/dc.sh` runs `docker compose` with the right env file (`ENV_FILE=.env.test`
selects the test instance):

```bash
scripts/dc.sh ps
scripts/dc.sh logs -f journals-file-monitor
scripts/dc.sh restart
```

## Activating or archiving a journal

Run the journal-manager commands inside the file-monitor container:

```bash
scripts/jm-proxy.sh journal list
ENV_FILE=.env.test scripts/jm-proxy.sh journal list
```

A newly created journal is only picked up by the file monitor after a restart
(`scripts/dc.sh restart journals-file-monitor`).
