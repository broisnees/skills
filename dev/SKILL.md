---
name: dev
description: Start the full local dev environment for whatever repo I'm in. Detects the stack, installs missing deps, sets up env files, starts databases and services, runs the dev server(s), and reports the URLs. Use when I say "dev", "start dev", "run dev", "spin it up", "start the app", or "get this running".
---

# dev

One word, everything running. Figure out the repo, start it, prove it's up.

## 1. Look for the documented way first

In order, stop at the first that defines how to start the app:

1. A project skill or `CLAUDE.md` / `AGENTS.md` section on running dev.
2. `Makefile` / `justfile` / `Taskfile.yml` target named `dev`, `start`, `up`.
3. `package.json` scripts (`dev`, `start:dev`, `start`), turbo/nx workspaces.
4. `docker-compose*.yml` / `compose*.yaml`, `Procfile`, `.devcontainer`.
5. Language defaults: `manage.py runserver`, `uvicorn`, `go run`, `cargo run`,
   `dotnet watch`, `rails s`, `mix phx.server`.
6. README "Getting started" / "Development" section.

## 2. Prepare (only what is missing)

- Package manager from the lockfile (`pnpm-lock.yaml`, `bun.lock`, `yarn.lock`,
  `package-lock.json`, `uv.lock`, `poetry.lock`, `go.sum`). Install only if deps
  are absent or the lockfile is newer than the install.
- Runtime version from `.nvmrc`, `.tool-versions`, `.python-version`, `mise.toml`.
- `.env` missing but `.env.example` exists: copy it, then list the keys that
  still need real values. Never invent secrets; ask me for them with
  `request_secret` if the app can't start without them.
- Databases and infra (postgres, redis, etc.): `docker compose up -d <services>`.
  Run pending migrations and seed only if the repo has a script for it.

## 3. Start

- Long-running processes go in the background, one per service:
  inside Deck (`DECK_SOCKET` set) use the deck run tools so I see each pane;
  otherwise Bash with `run_in_background`.
- Before starting, check whether it is already running (port in use by this
  repo's process). Reuse it instead of starting a duplicate. Never kill a
  process by port or name; only by a PID I started, after checking its command line.
- Wait for readiness (log line like "ready", "listening", or the port answering),
  not a fixed sleep.

## 4. Report

```
web     http://localhost:3000   ready
api     http://localhost:8000   ready
db      postgres via docker     up
needs   STRIPE_KEY in .env (app runs, payments disabled)
```

If something fails to start, show the error lines, fix the obvious cause
(missing dep, wrong node version, port taken by an old run of this repo), and
retry once. Still failing: report and stop.
