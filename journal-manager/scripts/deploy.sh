#! /usr/bin/env bash
set -euo pipefail

#   usage: deploy.sh [test|production] [start|stop]
#
# production uses .env, test uses .env.test.

SCRIPT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

BUILD_MODE="${1:-test}"
DEPLOY_ACTION="${2:-start}"

case "${BUILD_MODE}" in
    test)       export ENV_FILE=".env.test" ;;
    production) export ENV_FILE=".env" ;;
    *) echo "The mode: ${BUILD_MODE} is not recognized." >&2; exit 1 ;;
esac

echo "Mode: ${BUILD_MODE} (${ENV_FILE}), action: ${DEPLOY_ACTION}"

case "${DEPLOY_ACTION}" in
    start) "${SCRIPT_PATH}/dc.sh" up -d --build --force-recreate ;;
    stop)  "${SCRIPT_PATH}/dc.sh" stop ;;
    *) echo "The action: ${DEPLOY_ACTION} is not recognized." >&2; exit 1 ;;
esac
