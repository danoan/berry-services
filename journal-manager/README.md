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
| `JM_CONTEXT` | Optional. Local journal-manager checkout used as build context instead of `JM_REPO_URL#JM_REF`. It includes uncommitted changes. |
| `JM_INSTALL_FROM` | `index` (default): install package `JM_VERSION` from the pip index. `source`: build journal-manager from the code of the build context, so no package needs to be published. |
| `JM_VERSION` | Package version installed from the pip index (`index` mode only). |
| `PIP_INDEX_URL`, `PIP_TRUSTED_HOST` | Private pip index (`index` mode only). Trusted host is only needed for plain http, leave it empty with https. |
| `JOURNALS_FILES_DIR` | Host folder with the journals (source files). |
| `SITE_DIR` | Host folder where the built site is written. |
| `CONFIG_DIR` | Host folder with the `jm` configuration. |
| `ADMIN_BASIC_AUTH` | Basic auth users (htpasswd, `$` doubled) protecting the web ui at `<name>-admin.${DOMAIN}`. |
| `DOMAIN`, `PROXY_NETWORK` | Traefik domain and external docker network. |

In `index` mode, `JM_REF` and `JM_VERSION` should normally point to the same release. In
`source` mode only `JM_REF` (or `JM_CONTEXT`) matters.
Production and test use different project names, folders and hostnames, so both can
run at the same time.

## Deploying

To try changes without publishing a package, use `JM_INSTALL_FROM=source` (optionally with
`JM_CONTEXT` pointing to your checkout) in `.env.test`.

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

## Web ui

The `journals-web` service serves the journal-manager web ui at
`<COMPOSE_PROJECT_NAME>-admin.${DOMAIN}`, behind basic auth. It shares the journals,
site and configuration folders with the other services, so what is done there is
applied to the live site:

- Create or register a journal: the file monitor detects the new folder, builds the index
  page again and starts watching the journal.
- Edit `mkdocs.yml`: the file monitor rebuilds the journal.
- Build: builds into a scratch folder and then replaces `site/<journal>` (or the whole
  site plus the index page for "Build all").
- Archive (deactivate) or activate: only changes the journal flag. An archived journal
  stays in the index page and stays accessible, but the file monitor no longer rebuilds
  it. It can still be built manually from the UI.

Journals must be placed directly inside the journals folder.

## Activating or archiving a journal

Run the journal-manager commands inside the file-monitor container:

```bash
scripts/jm-proxy.sh journal list
ENV_FILE=.env.test scripts/jm-proxy.sh journal list
```

A newly created journal is picked up by the file monitor automatically (it checks for new
journal folders every few seconds).
