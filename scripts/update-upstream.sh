#!/usr/bin/env bash
set -euo pipefail

# Checks Debian Trixie for the latest apt-cacher-ng package version and updates Dockerfile.
SUITE="trixie"
API_URL="https://sources.debian.org/api/src/apt-cacher-ng/"
DOCKERFILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/Dockerfile"

CURRENT=$(grep -E '^ARG APT_CACHER_NG_VERSION=' "${DOCKERFILE}" | cut -d= -f2)
LATEST=$(curl -fsSL "${API_URL}" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for v in data.get('versions', []):
    if '${SUITE}' in v.get('suites', []):
        print(v['version'])
        break
")

if [[ -z "${LATEST}" ]]; then
    echo "ERROR: Could not resolve apt-cacher-ng version for suite '${SUITE}'" >&2
    exit 1
fi

echo "Current pinned version : ${CURRENT}"
echo "Latest Debian (${SUITE}): ${LATEST}"

if [[ "${CURRENT}" == "${LATEST}" ]]; then
    echo "Already up to date."
    exit 0
fi

sed -i "s/^ARG APT_CACHER_NG_VERSION=.*/ARG APT_CACHER_NG_VERSION=${LATEST}/" "${DOCKERFILE}"
echo "Updated ${DOCKERFILE} to ${LATEST}."
echo "Review with 'git diff', commit, and tag (e.g. git tag v${LATEST%%-*} && git push --tags) to publish."
