# Local Docker Validation

Use Docker through `scripts/local-tenki.mjs` to validate the same build/runtime
scripts before pushing a Tenki template build. This is a parity harness, not a
Tenki image export path.

Current Tenki docs describe Sandbox templates as Git-backed
`.tenki/template.json` builds that produce private Tenki images. They do not
document Dockerfile ingestion or importing a locally built Docker image into
Sandbox templates. Treat Docker as local feedback; Tenki remains the source of
truth for the deployable image.

## Local Tenki Commands

The local shim mirrors the Tenki sequence:

```bash
node scripts/local-tenki.mjs template build agent-on-demand-hermes
node scripts/local-tenki.mjs sandbox create --name agent-on-demand-hermes
node scripts/local-tenki.mjs sandbox exec --session agent-on-demand-hermes -- hermes --version
node scripts/local-tenki.mjs sandbox terminate --session agent-on-demand-hermes
```

Supported local commands:

- `template build`: reads `.tenki/template.json`, generates `.local-tenki/Dockerfile.generated`, and runs `docker build`.
- `sandbox create`: starts a named local sandbox container from the built image.
- `sandbox exec`: runs a command in the local sandbox.
- `sandbox read`: reads a file from the local sandbox.
- `sandbox write`: writes a file into the local sandbox.
- `sandbox list`: lists local sandbox containers.
- `sandbox status`: inspects one local sandbox container.
- `sandbox terminate`: removes one local sandbox container.

The old short aliases still work for scripts: `build`, `create`, `exec`,
`read`, `write`, `list`, `status`, and `terminate`.

## Build Locally

```bash
scripts/docker-build-local.sh
```

Requires Docker Desktop or another Docker daemon to be running.

This builds `agent-on-demand-hermes:local` from a generated Dockerfile based on
`.tenki/template.json`, then runs the same build scripts that Tenki runs:

- `template/setup-build.sh`
- `template/validate-build.sh`

Core builds set the Hermes installer default flags to
`--skip-setup --non-interactive --skip-browser` and set
`NODE_DEPS_TIMEOUT=30`. The flag skips bundled Chromium; the timeout bounds the
installer's remaining browser/TUI npm dependency step. Browser tooling, ffmpeg,
and provider/deployment CLIs are intentionally later modules so the first image
validates Hermes chat/session basics before expanding the surface area.

The core build pins the Hermes Agent checkout to the release tag:

```text
v2026.8.3
```

The latest local Docker build resolved that tag to:

```text
3c27eb6234bf91b8ceee9e9071591b31e9b148cb
Hermes Agent v0.20.0 (2026.8.3)
```

Override only when intentionally testing a new Hermes revision:

```bash
HERMES_AGENT_REF=<tag-or-branch> scripts/docker-build-local.sh
```

The installer endpoint remains the official Hermes bootstrap URL:

```text
https://hermes-agent.nousresearch.com/install.sh
```

## Runtime Config Check

Config-only check with a dummy key:

```bash
scripts/docker-run-check.sh
```

Paid smoke check with a real key:

```bash
NEBIUS_API_KEY=... scripts/docker-run-check.sh --real-key
```

The script runs:

```bash
agent-on-demand-setup
agent-on-demand-check
hermes --version
```

Do not use the dummy-key mode for live Hermes chat. It only validates that the
config files are shaped correctly. `hermes doctor` may still warn about missing
standard provider keys when only the custom Nebius provider is configured.

The fast check skips `hermes doctor` by default because doctor performs broader
environment and provider diagnostics that are noisy for the core Docker loop.
Run it explicitly when you want the wider Hermes health report:

```bash
scripts/docker-run-check.sh --doctor
```

## Export Contract

There is no direct local Docker image export to Tenki in the current docs.

The practical export path is:

1. Fix the Docker harness until local build/runtime checks pass.
2. Push the same source to the Git repo named in `.tenki/template.json`.
3. Run `tenki template build agent-on-demand-hermes`.
4. Launch a Tenki sandbox from the resulting image.
5. Run `agent-on-demand-setup`, `agent-on-demand-check`, and a real Hermes chat.

If Tenki later adds Dockerfile ingestion or OCI image import, the generated
Dockerfile can become the migration base. Until then, keep `.tenki/template.json`
and `template/*.sh` as the portable contract between Docker and Tenki.
