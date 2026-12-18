#!/usr/bin/env bash
set -euo pipefail

CACHE_DIR="/var/cache/apt-cacher-ng"
LOG_DIR="/var/log/apt-cacher-ng"

if [[ ! -w "${CACHE_DIR}" ]]; then
    echo "ERROR: ${CACHE_DIR} is not writable by $(id -u):$(id -g)" >&2
    exit 1
fi

if [[ ! -w "${LOG_DIR}" ]]; then
    echo "ERROR: ${LOG_DIR} is not writable by $(id -u):$(id -g)" >&2
    exit 1
fi

exec /usr/sbin/apt-cacher-ng -c /etc/apt-cacher-ng ForeGround=1 "$@"
