#!/usr/bin/env bash
set -euo pipefail
set +x

fail=0

check_file() {
  local path="$1"
  if [ -f "$path" ]; then
    printf 'OK: %s exists\n' "$path"
  else
    printf 'FAIL: %s missing\n' "$path"
    fail=1
  fi
}

export PATH="$HOME/.local/bin:$PATH"

command -v hermes >/dev/null && hermes --version || {
  printf '%s\n' "FAIL: hermes is not on PATH"
  fail=1
}

check_file "$HOME/.hermes/config.yaml"
check_file "$HOME/.hermes/.env"

if [ -f "$HOME/.hermes/config.yaml" ]; then
  grep -q 'custom:nebius-token-factory' "$HOME/.hermes/config.yaml" || {
    printf '%s\n' "FAIL: Hermes custom provider not present"
    fail=1
  }
  grep -q 'Qwen/Qwen3-235B-A22B-Instruct-2507' "$HOME/.hermes/config.yaml" || {
    printf '%s\n' "FAIL: Hermes backing model not present"
    fail=1
  }
  grep -q 'nebius-hermes-model' "$HOME/.hermes/config.yaml" || {
    printf '%s\n' "FAIL: Hermes model alias not present"
    fail=1
  }
fi

if [ "$fail" -eq 0 ]; then
  printf '%s\n' "OK: Hermes Agent runtime config looks ready"
  if [ "${AOD_RUN_HERMES_DOCTOR:-0}" = "1" ]; then
    hermes doctor || true
  else
    printf '%s\n' "SKIP: hermes doctor not run in fast validation path"
  fi
else
  exit "$fail"
fi
