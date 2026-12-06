#! /usr/bin/env bash
set -euo pipefail

# Run a journal-manager (jm) command inside the running file-monitor container.
#   scripts/jm-proxy.sh journal list
#   ENV_FILE=.env.test scripts/jm-proxy.sh journal list

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

exec "${SCRIPT_PATH}/dc.sh" exec journals-file-monitor jm "$@"
