# AI Office OS

AI Office OS is an open-source workshop demo for a controlled AI workflow around
business tasks.

The public MVP shows this flow:

```text
business request
-> structured task
-> scenario retrieval
-> plan DAG + automation readiness
-> approvals
-> executor-based run
-> artifact + automation map
-> review
-> candidate scenario
```

It is not a production SaaS, autonomous AI company, or chat-only assistant. The
goal is to demonstrate a practical architecture: scenario memory, Plan DAG,
readiness assessment, human approvals, executor nodes, reviewable artifacts,
automation discovery, event log, and impact summary.

## Current Status

The repository is prepared for workshop MVP development. Product, architecture,
roadmap, setup, and task cards live in `docs/`.

The current implementation is still early: backend health endpoint exists, and
the next implementation work starts from the domain models in `docs/kanban.md`
and `tasks.json`.

## MVP Focus

The MVP is built around a convincing end-to-end workflow:

- `content_plan` as the first validated scenario/fragment;
- `gtm_launch` as the primary demo workflow;
- prompt-first BusinessTask intake;
- scenario retrieval and composition;
- Plan DAG generation;
- automation readiness per node;
- plan and node approval before execution;
- execution only for approved automated nodes;
- visual control plane UI with reusable workspace shell, sidebar, breadcrumbs,
  right inspector, graph node cards, artifact viewer, review timeline, event log
  and automation-map patterns;
- visible research node with sources, assumptions, confidence and degraded
  mode;
- rules-first automation readiness with LLM-assisted explanations;
- automation opportunity map with actionable n8n/MCP/API/manual fallback
  blueprints;
- artifact review and event trace.

The MVP should prove OS-value, not just prompt-to-document generation. A good
demo must visibly show graph, approvals, readiness, sources, automation map and
scenario reuse.

## Requirements

- Python 3.12
- Git
- uv
- Node.js 20+ when frontend work starts
- Docker Desktop when local services are needed
- Supabase project for deployed demo

Install uv:

```bash
pip install uv
```

## Setup

```bash
uv venv
uv sync --extra dev
uv run pytest
```

Run the backend health endpoint:

```bash
uv run uvicorn backend.app.main:app --reload
```

Open:

```text
http://localhost:8000/health
```

Frontend will be added during roadmap phase M8. Expected command after that:

```bash
cd frontend
npm install
npm run dev
```

## Environment

Copy `.env.example` to `.env` and fill only local secrets there. Do not commit
`.env` files.

Important variables:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `DATABASE_URL`
- `LLM_PROVIDER`
- `LLM_API_KEY`
- `DEMO_SESSION_SECRET`
- `DEMO_DAILY_TOKEN_LIMIT`
- `HTTP_PROXY`
- `HTTPS_PROXY`

`SUPABASE_SERVICE_ROLE_KEY`, `LLM_API_KEY`, and `DEMO_SESSION_SECRET` are
backend/server-side only.

## Public Docs

- [Product](docs/product.md)
- [Architecture](docs/architecture.md)
- [Roadmap](docs/roadmap.md)
- [Task cards](docs/kanban.md)
- [Setup](docs/setup.md)
- [Implementation loop](docs/implementation-loop.md)

## Project Layout

```text
.
|-- backend/
|   `-- app/
|       `-- main.py
|-- docs/
|   |-- product.md
|   |-- architecture.md
|   |-- roadmap.md
|   |-- kanban.md
|   |-- setup.md
|   `-- implementation-loop.md
|-- scripts/
|   `-- ralph.sh
|-- .env.example
|-- pyproject.toml
|-- tasks.json
|-- requirements.txt
`-- requirements-dev.txt
```

## Quality Commands

```bash
uv run ruff format .
uv run ruff check .
uv run mypy backend
uv run pytest
```

## Ralph / Iterative Agent Loop

The repository includes `scripts/ralph.sh` for one-task-at-a-time development
through Codex or Claude.

Prepare active queue files before running it:

```bash
cp tasks.example.json tasks.json
cp progress.example.txt progress.txt
bash scripts/ralph.sh
```

Replace example tasks with real tasks generated from `docs/kanban.md` before
starting serious implementation. The current `tasks.json` is synced to the
public MVP task cards.

## Public MVP Limitations

The public MVP does not include billing, full auth/RBAC, production
integrations, autonomous external actions, or production SaaS operations.
