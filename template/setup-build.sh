#!/usr/bin/env bash
set -euo pipefail
set +x

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Hermes `--skip-browser` skips Playwright/Chromium, but the installer still
# runs noncritical browser/TUI npm dependency installs. Keep those bounded for
# template builds; the CLI harness remains usable if they time out.
export NODE_DEPS_TIMEOUT="${NODE_DEPS_TIMEOUT:-30}"

curl -fsSL https://hermes-agent.nousresearch.com/install.sh \
  | bash -s -- ${HERMES_INSTALL_FLAGS:---skip-setup --non-interactive --skip-browser}

export PATH="$HOME/.local/bin:$PATH"
install -d -m 755 "$HOME/.local/bin" "$HOME/workspace" "$HOME/agent-on-demand"
cp "$ROOT/docs/session-quickstart.md" "$HOME/agent-on-demand/README.md"

install -m 755 "$ROOT/template/configure-runtime.sh" "$HOME/.local/bin/agent-on-demand-setup"
install -m 755 "$ROOT/template/check-runtime.sh" "$HOME/.local/bin/agent-on-demand-check"

cat > "$HOME/workspace/AGENTS.md" <<'EOF'
# Agent on Demand Workspace

Hermes Agent is the harness in this environment. Use it to inspect, edit, run,
and validate the project from inside the Tenki sandbox.

Default backing provider:

- Provider: nebius-token-factory
- Model: Qwen/Qwen3-235B-A22B-Instruct-2507

Do not print API keys. Do not commit `.env` files.
EOF

printf '%s\n' "OK: Hermes Agent harness installed"
hermes --version
