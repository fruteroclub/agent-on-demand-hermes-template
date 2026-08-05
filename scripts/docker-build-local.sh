#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

IMAGE_NAME="${IMAGE_NAME:-agent-on-demand-hermes:local}"

LOCAL_TENKI_IMAGE="$IMAGE_NAME" node scripts/local-tenki.mjs build agent-on-demand-hermes

printf 'OK: built %s\n' "$IMAGE_NAME"
