# Agent On Demand Hermes Template - Builder Notes

This child project is the pushable Tenki template artifact for the Agent on
Demand Hermes implementation.

Hermes Agent is the harness. Nebius Token Factory is only the backing provider.
Do not treat `NousResearch/Hermes-*` as the harness; those are optional backing
model aliases.

## Current Shape

- Tenki template spec: `.tenki/template.json`
- Build scripts: `template/*.sh`
- Local Tenki/Docker shim: `scripts/local-tenki.mjs`
- Local validation docs: `docs/local-docker.md`
- Docker validation guide: `docs/docker-validation-guide.md`
- Session learner docs: `docs/session-quickstart.md`

The local Docker path is a parity harness, not a Tenki export path. Current
Tenki docs use Git-backed `.tenki/template.json` builds. Keep the Tenki spec and
`template/*.sh` scripts as the source of truth, and let Docker generate from
that contract for local feedback.

## Validation Path

Run from this directory:

```bash
npm run validate
npm run check:shell
npm run docker:build
npm run docker:check
```

For Tenki-shaped local operations:

```bash
node scripts/local-tenki.mjs template build agent-on-demand-hermes
node scripts/local-tenki.mjs sandbox create --name agent-on-demand-hermes
node scripts/local-tenki.mjs sandbox exec --session agent-on-demand-hermes -- hermes --version
node scripts/local-tenki.mjs sandbox terminate --session agent-on-demand-hermes
```

The successful local image is expected to be tagged as:

```text
agent-on-demand-hermes:local
```

## Known Installer Findings

Local Docker validation already surfaced these Hermes installer behaviors:

- `--skip-browser` skips Playwright/Chromium, but still runs browser/TUI npm
  dependency steps.
- `template/setup-build.sh` sets `NODE_DEPS_TIMEOUT=30` so those optional npm
  phases are bounded for the core harness build.
- `template/setup-build.sh` pins Hermes Agent to release tag `v2026.8.3`.
  Change this only with a fresh
  local Docker build/check and documentation update.
- The installer may warn that `ffmpeg` is missing. Treat voice/browser support
  as a follow-on module unless the current task explicitly needs it.
- The upstream Hermes checkout may hit a `uv.lock` mismatch and fall back to a
  PyPI resolve. This is currently nonfatal.

Do not remove these notes unless you have revalidated a newer Hermes installer
and updated docs with evidence.

## Secrets And Auth

- Never print, commit, or bake Tenki/Nebius/API keys into files or images.
- Runtime setup must keep `NEBIUS_API_KEY` as a session/runtime value.
- The local Tenki API key was invalid/revoked at last check, so remote Tenki
  build and sandbox launch were blocked. Do not claim remote Tenki validation
  until auth is refreshed and a real build/run is completed.
- A dummy-key `scripts/docker-run-check.sh` validates config shape only. It is
  not a paid chat smoke test.

## Parallel Work Rules

- Keep edits scoped to this child project unless Mel explicitly asks otherwise.
- Preserve existing implementation decisions unless you are intentionally
  superseding them with evidence.
- If validation status changes, update relevant docs in this child project and
  notify the parent workstream owner so `STATUS.md` can be updated.
- If you add Hermes skills, browser support, ffmpeg, Railway, Vercel,
  Cloudflare, or other builder CLIs, treat them as explicit modules with their
  own validation commands rather than silently expanding the core build.
- Clean up local sandbox containers after testing:

```bash
node scripts/local-tenki.mjs sandbox list
node scripts/local-tenki.mjs sandbox terminate --session <name>
```

## Remote Tenki Path

Once this directory is pushed to its owning Git repo and Tenki auth is refreshed:

```bash
tenki template build agent-on-demand-hermes
tenki sandbox create --name agent-on-demand-hermes --image agent-on-demand-hermes
```

Then inside the sandbox:

```bash
agent-on-demand-setup
agent-on-demand-check
hermes
```

The final public tutorial is not complete until a real Tenki sandbox and a real
Hermes Agent chat smoke test pass.
