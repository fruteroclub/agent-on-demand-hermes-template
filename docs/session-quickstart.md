# Session Quickstart

Use this after a Tenki session starts from the template image.

## 1. Confirm Tooling

```bash
node --version
npm --version
hermes --version
command -v agent-on-demand-setup
```

## 2. Configure Nebius Token Factory

Keep the key out of shell history:

```bash
read -rs NEBIUS_API_KEY
export NEBIUS_API_KEY
agent-on-demand-setup
```

The setup writes:

- `~/.hermes/.env`
- `~/.hermes/config.yaml`

This configures Hermes Agent itself. The default backing provider is
`custom:nebius-token-factory`; the default backing model is
`Qwen/Qwen3-235B-A22B-Instruct-2507`. The Hermes-4 model is available as the
`nebius-hermes-model` alias.

## 3. Check Configuration

```bash
agent-on-demand-check
hermes doctor
```

Expected config file signal:

```text
custom:nebius-token-factory
```

## 4. Start Hermes Agent

```bash
mkdir -p ~/workspace
cd ~/workspace
hermes
```

`hermes --tui` is optional. The base template validates the CLI path first;
browser/TUI dependencies may be installed as a follow-on module.

Prompt:

```text
Create a small static website in ./site for an AI builder workshop. Use plain
HTML, CSS, and JavaScript. Include a landing section, a three-step agenda, and a
small interactive checklist. Add an npm script that serves the site locally.
```

## 5. Run The Site

Follow the command Hermes creates. For a plain static site, a typical command is:

```bash
cd site
npx serve . --listen 3000
```

Expose port `3000` from Tenki if you want a browser preview.
