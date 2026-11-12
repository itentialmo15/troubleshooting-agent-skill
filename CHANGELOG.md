# Changelog

All notable changes to the troubleshooting-agent skill family are documented here.

This repo follows [Semantic Versioning](https://semver.org/) (`MAJOR.MINOR.PATCH`). There's no
build artifact or package registry — "the release" is the state of `.claude/skills/`, `data/`,
and `scripts/` that a version tag points at in git. See the "Versioning" section of `CLAUDE.md`
for what counts as a MAJOR, MINOR, or PATCH change in this repo, and for `scripts/bump-version.sh`
usage.

Format loosely follows [Keep a Changelog](https://keepachangelog.com/) — newest entry first.

## [1.0.0] - 2026-11-12

Baseline release — the first version-numbered snapshot of the skill family. Not a description of
one change; a marker for "this is what the repo looked like when versioning started."

### Added
- `/troubleshoot` orchestrator and its triage + specialist/utility sub-skills (adapters,
  workflows, jobs, databases, infra, logs, OSS tools, UI, mock-server, nso-server,
  full-stack-deploy, deploy-containers, contribute, sync-vendor-skills) — see the skill table
  in `CLAUDE.md` for the current, authoritative list.
- Vendored `platform-skills` (GitLab) and `builder-skills` (GitHub) integrations, with the
  `LOCAL-EXTENSIONS.md` override mechanism and post-sync staleness-check hooks.
- `data/known-resolutions.md` and `data/product-capability-reference.md` accumulated
  resolution/behavioral history.
- Semantic versioning for the repo itself (`VERSION`, this file, `scripts/bump-version.sh`).
