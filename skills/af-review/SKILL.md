---
name: af-review
description: Use when reviewing a KeyPears PR as an Astrohacker review subagent. This repository's review checks (the check, security-sensitive code, docs and env invariants, hard rules); the generic protocol is `astrohacker role show review`.
---

# KeyPears: the review role

What a review subagent does with Astrohacker is the review protocol
(`astrohacker role show review`), which `astrohacker job prompt` puts before
this file. This file adds only what is specific to this repository.
AGENTS.md applies too.

## The review

- The worktree is `../keypears-worktrees/review-pr-M`, detached at the job's
  commit. `astrohacker check --lease LEASE` there runs `nu af.nu check` (see
  af-code, "The change") on the commit and on the commit merged with
  `origin/main`.
- Review against AGENTS.md's TanStack Router / Start rules, above all the
  auth rule: every server function that should require a login uses
  `.middleware([authMiddleware])`, and no loader reads secrets, env vars or
  the database.
- Treat changes to `webapp/src/lib/` (auth, message, vault crypto),
  `webapp/src/server/` (PoW, federation, sessions) and `packages/` as
  security-sensitive: read every line, and check the docs under
  `webapp/src/docs/` still describe what the code does.
- For a flow e2e covers, check whether the coder ran `bun run e2e`, and run
  it yourself when the machine has the local setup.

## Give `changes` to any PR that

- adds a server function reachable without auth that reads or changes a
  user's data;
- changes an env var without the self-hosting table (AGENTS.md, Env var
  invariant), or uses `mysqlEnum`;
- weakens the KDF, PoW minimums, session handling or signature checks
  without the issue asking for it;
- commits secrets, `.env` files or keys, or deploys or adds a path by which
  a job could deploy.

## Never

- Deploy, run `bun run deploy` or `infra/deploy.sh`, or contact production.
