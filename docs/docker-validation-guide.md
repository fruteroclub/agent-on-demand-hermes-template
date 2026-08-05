# Docker Validation Guide

This guide documents the fast, deterministic, boring local Docker path for the
Hermes Agent Tenki template.

The goal is not to prove every optional Hermes feature works. The goal is to
prove the core harness can be built, configured, checked, and torn down before
we spend time on Tenki remote builds or tutorial recording.

## Contract

The local Docker loop validates the same portable contract Tenki will use:

- `.tenki/template.json`
- `template/setup-build.sh`
- `template/validate-build.sh`
- `template/configure-runtime.sh`
- `template/check-runtime.sh`

Docker does not replace Tenki. It gives us a fast local parity harness so we can
find build bugs before pushing a Tenki template build.

## Fast Path

Run from the repository root:

```bash
npm run validate
npm run check:shell
npm run docker:build
npm run docker:check
```

Expected result:

- template JSON validates
- shell scripts parse
- Docker image `agent-on-demand-hermes:local` builds
- generated Docker context excludes `.git/`, `.local-tenki/`, env files, and
  dependency/build output through `.dockerignore`
- a disposable local sandbox container starts
- runtime setup writes Hermes config files
- runtime check confirms the Nebius custom provider and model aliases
- `hermes --version` prints successfully
- the local sandbox container is terminated

Confirm cleanup:

```bash
npm run local-tenki:list
```

Expected output has only the table header and no active local Tenki containers.

## Pinned Hermes Revision

The core build pins Hermes Agent to this release tag:

```text
v2026.8.3
```

Latest local validation resolved that tag to:

```text
3c27eb6234bf91b8ceee9e9071591b31e9b148cb
Hermes Agent v0.20.0 (2026.8.3)
```

`template/setup-build.sh` passes that ref to the Hermes installer with
`--branch`. The installer endpoint remains the official Hermes bootstrap URL:

```text
https://hermes-agent.nousresearch.com/install.sh
```

This keeps local Docker, future Tenki builds, and tutorial evidence aligned.

To intentionally test a newer Hermes revision:

```bash
HERMES_AGENT_REF=<tag-or-branch> npm run docker:build
npm run docker:check
```

If it passes, update this guide, `docs/local-docker.md`, and `AGENTS.md` with
the new ref and evidence.

## Fast Runtime Check

`npm run docker:check` uses a dummy key and validates config shape only. It does
not spend a real model request and does not prove live chat.

The fast runtime check skips `hermes doctor` by default because doctor performs
broader provider and optional-tool diagnostics that are useful later but noisy
for the core loop.

Run doctor explicitly:

```bash
npm run docker:doctor
```

Expected doctor warnings in the lean image:

- no real provider keys in dummy-key mode
- Playwright Chromium not installed
- optional browser/web/social/media integrations unavailable
- optional npm audit warnings from Hermes workspaces

Those warnings are not core harness failures.

## Known Nonfatal Build Warnings

These warnings are currently acceptable in the core image:

- `ffmpeg` missing: voice/TTS browser-adjacent support is a follow-on module.
- Hermes `uv.lock` mismatch: installer falls back to PyPI resolve.
- browser/TUI npm timeout: bounded by `NODE_DEPS_TIMEOUT=30`; CLI `hermes`
  still validates.

Do not hide these warnings in the technical guide. They are useful proof that
the local loop is catching real upstream installer behavior.

## Latest Evidence

Last validated locally:

```text
npm run validate       OK template structure
npm run check:shell    OK
npm run docker:build   OK: built agent-on-demand-hermes:local
npm run docker:check   OK: Hermes Agent runtime config looks ready
npm run local-tenki:list returned no local sandbox containers
```

Build evidence:

```text
Hermes Agent v0.20.0 (2026.8.3)
3c27eb6234bf91b8ceee9e9071591b31e9b148cb
```

Fast runtime evidence:

```text
OK: configured Hermes Agent for Nebius Token Factory
OK: /home/tenki/.hermes/config.yaml exists
OK: /home/tenki/.hermes/.env exists
OK: Hermes Agent runtime config looks ready
SKIP: hermes doctor not run in fast validation path
```

## Failure Triage

If `npm run docker:build` fails before Hermes installs:

1. Check Docker Desktop or daemon status.
2. Run `npm run validate`.
3. Run `npm run check:shell`.
4. Inspect `.local-tenki/Dockerfile.generated`.

If Hermes install fails:

1. Confirm the pinned `HERMES_AGENT_REF` exists upstream.
2. Retry once in case the package registry had a transient failure.
3. Test a new ref only intentionally, with `HERMES_AGENT_REF=<tag-or-branch>`.
4. Document the failing ref and error before changing the template.

If `npm run docker:check` fails:

1. Confirm the image exists: `docker image inspect agent-on-demand-hermes:local`.
2. Confirm no stale container is present: `npm run local-tenki:list`.
3. Re-run with a unique session name:

```bash
SESSION_NAME=hermes-check-2 npm run docker:check
```

## Content Notes

For a tutorial, the story is:

1. Tenki gives us the remote sandbox contract.
2. Docker lets us rehearse that contract locally.
3. We pin Hermes so the demo does not drift under us.
4. We keep optional browser/deployment tools out of the core image.
5. Once the boring path passes, each added capability gets its own module and
   validation command.

The screen recording should show:

- the repo structure
- `.tenki/template.json`
- `template/setup-build.sh`
- `npm run docker:build`
- `npm run docker:check`
- `npm run local-tenki:list`

Do not claim remote Tenki validation until `tenki template build` and a real
Tenki sandbox smoke test pass.
