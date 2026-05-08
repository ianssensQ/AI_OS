# AI Office OS

AI Office OS is planned as a working system for an AI-assisted office: frontend dashboard, FastAPI backend, Supabase database, LangGraph agents, and n8n integrations.

## Current Status

This repository is prepared for development. The initial project tooling is configured, while product code will be added in small verified steps.

## Requirements

- Python 3.12
- Git
- uv
- Docker Desktop, when local services are needed
- Node.js 20+, when frontend work starts

Install uv:

```bash
pip install uv
```

## WSL Setup

Recommended on Windows: use Ubuntu in WSL and run Python tooling there.

Install Ubuntu if WSL has no default distro yet:

```powershell
wsl --list --online
wsl --install Ubuntu-24.04
```

Restart the terminal after installation, then open WSL:

```powershell
wsl
```

Inside Ubuntu, install Python 3.12 tooling and uv:

```bash
sudo apt update
sudo apt install -y python3.12 python3.12-venv python3-pip pipx
pipx ensurepath
pipx install uv
export PATH="$HOME/.local/bin:$PATH"
```

If your WSL shell prompt ends with `%`, you are probably using zsh. Persist the path there:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

If your WSL shell prompt ends with `$`, persist the path in bash:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

Go to this repository from WSL:

```bash
cd /mnt/c/Users/ianss/.codex/worktrees/1b9a/AI_OS-1
```

Then run:

```bash
uv venv --python 3.12
uv sync --extra dev
uv run pytest
```

## Setup With uv

```bash
uv venv
uv sync --extra dev
```

Alternative uv pip workflow:

```bash
uv venv
uv pip install -r requirements-dev.txt
```

Run the backend health endpoint:

```bash
uv run uvicorn backend.app.main:app --reload
```

Open:

```text
http://localhost:8000/health
```

## Setup With pip

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
```

On Linux/macOS:

```bash
source .venv/bin/activate
pip install -r requirements-dev.txt
```

## Quality Commands

```bash
uv run ruff format .
uv run ruff check .
uv run mypy backend
uv run pytest
```

With pip, run the same tools directly after installing `requirements-dev.txt`:

```bash
ruff format .
ruff check .
mypy backend
pytest
```

## Environment

Copy `.env.example` to `.env` and fill only local secrets there. Do not commit `.env` files.

Important variables:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `DATABASE_URL`
- `HTTP_PROXY`
- `HTTPS_PROXY`
- `N8N_WEBHOOK_URL`

## Project Layout

```text
.
|-- backend/
|   `-- app/
|       `-- main.py
|-- docs/
|   `-- instruction.md
|-- .env.example
|-- pyproject.toml
|-- requirements.txt
`-- requirements-dev.txt
```

## Next Steps

1. Add `docs/product.md`, `docs/architecture.md`, and `docs/kanban.md`.
2. Expand the FastAPI backend structure.
3. Initialize the React/Vite frontend.
4. Add Docker Compose for n8n and local infrastructure.
