#! /usr/bin/env bash
set -euo pipefail

# docker compose wrapper: always run from the service root with an explicit env file.
#   ENV_FILE=.env.test scripts/dc.sh ps

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_PATH="$(dirname "${SCRIPT_PATH}")"

cd "${SERVICE_PATH}"
ENV_FILE="${ENV_FILE:-.env}"

if [[ ! -f "${ENV_FILE}" ]]
then
    echo "Env file not found: ${SERVICE_PATH}/${ENV_FILE} (copy ${ENV_FILE}.example)." >&2
    exit 1
fi

exec docker compose --env-file "${ENV_FILE}" "$@"
