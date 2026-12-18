---
name: dev
description: Start everything this repo needs for local dev and report the URLs. Use for "dev", "start dev", "spin it up".
---

# dev

Get the repo running with one word.

## Find how it starts

Use the first one that exists:

1. Run instructions in a project skill, `CLAUDE.md` or `AGENTS.md`.
2. A `dev`, `start` or `up` target in a `Makefile`, `justfile` or `Taskfile`.
3. A `dev` or `start` script in `package.json`.
4. `docker-compose` / `compose.yaml`, or a `Procfile`.
5. The stack default (`manage.py runserver`, `uvicorn`, `go run`, `cargo run`, `dotnet watch`).
6. The README.

## Prepare (only what's missing)

- Install deps with the package manager the lockfile points to.
- Use the runtime version from `.nvmrc`, `.tool-versions` or `mise.toml`.
- If there's no `.env`, copy `.env.example` and list any keys that still need real values. Never invent secrets.
- Start the DB and other infra with `docker compose up -d`. Run migrations if the repo has a script for them.

## Start

- Run each service in the background. Inside Deck, use the deck run tools. Otherwise, use Bash with `run_in_background`.
- If it's already running, reuse it. Only stop processes I started, and only by PID.
- Wait for a ready log line or for the port to answer. Don't use a fixed sleep.

## Report

```
web  http://localhost:3000  ready
api  http://localhost:8000  ready
db   postgres (docker)      up
todo STRIPE_KEY missing in .env
```

If a service fails, show the error, fix the obvious cause, and retry once. If it still fails, report it and stop.
