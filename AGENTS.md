# AGENTS.md

This repository builds one container image: Tor plus an optional Privoxy
HTTP front-end on Alpine, supervised by s6-overlay, published as
`ghcr.io/arasemco/tor:latest` and `:<IMAGE_VERSION>` (the version in
`VERSION`, see the commit rule below).

## Read first

- Project knowledge — boot sequence, every env var, defaults, the firewall,
  ownership model, compose examples, version pinning, CI: `.agent/skills/docker-tor/SKILL.md`
  (variable tables in `.agent/skills/docker-tor/references/env-vars.md`).
- User-facing documentation: `README.md`.

## Rules

- Build with `bash bake.sh` (add `--push` or `--print`). Never `docker build`
  or `compose build` for a release: `docker-bake.hcl` overrides the Dockerfile
  ARG defaults and is the source of truth for versions.
- Commit subjects are conventional (`fix(scope): ...`, `feat: ...`, `docs: ...`):
  `.githooks/commit-msg` rejects anything else, and `.githooks/post-commit` bumps
  `VERSION` from the type (`feat` minor, `!`/`BREAKING CHANGE:` major, other
  types patch) and folds it into the commit. Enable both once per clone with
  `git config core.hooksPath .githooks`; the image tag is that version, not
  `TOR_VERSION`. `VERSION_BUMP_SKIP=1` skips the bump.
- Bump package versions in `docker-bake.hcl` and keep the `Tor/Dockerfile` ARG
  defaults in sync; take s6 digests from the release's `.sha256` files and update
  all four pins together.
- Follow the config-write pattern in `Tor/services/*/run`: build the file in a
  temp file inside a root-owned directory, then rename it into place. Never
  write through a path the daemon user can replace with a symlink.
- CI (`.github/workflows/docker-build-push.yml`) runs `lint` (shellcheck,
  hadolint, `compose config`), then `test` (bake `--load`, `smoke-test.sh`,
  Trivy report), then `build-and-push`; it publishes only on non-PR events.
  Reproduce those checks locally before pushing.
- Update `.agent/skills/docker-tor/` whenever behavior, defaults, or the
  compose examples change.
