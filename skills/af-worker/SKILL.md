---
name: af-worker
description: Use when running as a KeyPears worker or runner seat for Astrohacker: wait for jobs and run one subagent per lease. This repository's worker rules; the generic protocol is `astrohacker role show worker` (or `role show runner`).
---

# KeyPears: the worker role

Read the generic protocol first: `astrohacker role show worker`, or
`astrohacker role show runner` for a runner serving this project. It says how
a shift starts, waits, starts and continues subagents, and what a worker
never does. This file adds only what is specific to this repository.
AGENTS.md applies too.

## This repository

- The primary checkout is `<work folder>/keypears` (`~/dev/keypears` on
  `rxc`), always on `main`. Job worktrees live beside it in
  `../keypears-worktrees/`, made only with `astrohacker worktree start`.
- `astrohacker setup` runs `nu af.nu setup` (`bun install --frozen-lockfile`
  at the workspace root); `astrohacker check` runs `nu af.nu check`.
- Issues and PRs live in Astrohacker (`"issues": "factory"`), never on
  GitHub. GitHub holds git only.
- There is no deploy hook: KeyPears deploys (`infra/deploy.sh`) stay with a
  person. Never run them.

## Never

- Deploy, or run `bun run deploy`, `infra/deploy.sh`, Terraform applies or
  anything that writes to AWS or DNS.
- File, comment on, label or merge issues or PRs on GitHub.
- Write instruction files into the work folder or any folder above this
  checkout.
