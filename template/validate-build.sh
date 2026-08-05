#!/usr/bin/env bash
set -euo pipefail

command -v node >/dev/null
command -v npm >/dev/null
command -v hermes >/dev/null
command -v jq >/dev/null
command -v rg >/dev/null
command -v agent-on-demand-setup >/dev/null
command -v agent-on-demand-check >/dev/null

test -f "$HOME/agent-on-demand/README.md"
test -f "$HOME/workspace/AGENTS.md"

printf '%s\n' "OK: build validation passed"
