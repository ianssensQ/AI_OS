# AI Office OS: локальный запуск

Статус: публичный setup для workshop MVP

Документ описывает безопасный локальный запуск open-source demo.

## 1. Требования

Нужно установить:

- Python 3.12;
- uv;
- Node.js 20+;
- Git;
- Docker Desktop, если используется локальная БД или локальные сервисы;
- Supabase project для deployed demo.

## 2. Backend setup

```bash
uv venv
uv sync --extra dev
```

Проверка:

```bash
uv run pytest
```

Запуск backend:

```bash
uv run uvicorn backend.app.main:app --reload
```

Health endpoint:

```text
http://localhost:8000/health
```

### Windows troubleshooting

If PowerShell cannot find `python`, `uv`, or `bash`, use one of these setup
paths before running checks:

Option A - WSL Ubuntu:

```powershell
wsl --install Ubuntu-24.04
```

Restart the terminal, open Ubuntu, then install Python tooling:

```bash
sudo apt update
sudo apt install -y python3.12 python3.12-venv python3-pip pipx
pipx ensurepath
pipx install uv
```

Option B - Native Windows:

1. Install Python 3.12 from python.org.
2. Reopen PowerShell so `python` is on PATH.
3. Install uv:

```powershell
python -m pip install uv
```

If Git Bash is installed but `bash` is not on PATH, run scripts with the full
path:

```powershell
& "C:\Program Files\Git\bin\bash.exe" scripts/ralph.sh
```

## 3. Frontend setup

Frontend будет добавлен на этапе roadmap M8.

Ожидаемый запуск после добавления frontend:

```bash
cd frontend
npm install
npm run dev
```

Default frontend URL:

```text
http://localhost:5173
```

## 4. Environment

Создайте локальный `.env` на основе `.env.example`.

Секреты нельзя коммитить.

Минимальные переменные:

```text
APP_ENV=
APP_HOST=
APP_PORT=

SUPABASE_URL=
SUPABASE_ANON_KEY=
SUPABASE_SERVICE_ROLE_KEY=
DATABASE_URL=

LLM_API_KEY=
LLM_PROVIDER=

DEMO_SESSION_SECRET=
DEMO_DAILY_TOKEN_LIMIT=

HTTP_PROXY=
HTTPS_PROXY=
```

`SUPABASE_SERVICE_ROLE_KEY`, `LLM_API_KEY` и `DEMO_SESSION_SECRET` должны
использоваться только backend/server-side.

## 5. Supabase

Deployed MVP использует Supabase PostgreSQL как основной data layer.

Схема должна покрывать:

- workspaces/demo sessions;
- business tasks;
- scenarios/scenario versions/scenario nodes;
- plans/plan tasks;
- scenario runs/run nodes;
- approvals;
- artifacts/reviews;
- events;
- research runs;
- automation suggestions;
- impact/cost-time estimates;
- session limits.

Для CI/test режима допустим in-memory repository, чтобы проверки не зависели от
внешних сервисов.

## 6. Quality commands

```bash
uv run ruff format .
uv run ruff check .
uv run mypy backend
uv run pytest
```

После добавления frontend:

```bash
cd frontend
npm run build
npm run lint
```

## 7. Demo verification

Когда MVP будет реализован, базовая проверка должна проходить так:

1. Запустить backend.
2. Запустить frontend.
3. Создать isolated session.
4. Создать business task.
5. Выбрать или создать/активировать `content_plan`.
6. Сгенерировать plan.
7. Увидеть scenario graph, plan graph и run graph skeleton.
8. Проверить readiness matrix с rules-first reasons, missing inputs/tools и
   proposed executors.
9. Утвердить plan и task nodes.
10. Запустить execution.
11. Проверить visible research output: sources, assumptions, confidence или
    degraded mode.
12. Проверить artifact.
13. Проверить automation opportunity map с минимум одним actionable blueprint.
14. Оставить review.
15. Посмотреть event log, impact summary и candidate scenario path.

## 8. Deployment verification

Для deployed demo дополнительно проверить:

1. Frontend открывается по публичному URL.
2. Backend health endpoint доступен.
3. Supabase connection работает.
4. Participant session создается без полноценной auth.
5. Данные разных sessions не смешиваются.
6. LLM key не попадает в frontend.
7. Per-session limit работает.
8. Research degraded mode понятен, если внешний research недоступен.
9. Demo flow показывает graph, approvals, readiness, sources, automation map и
   scenario reuse, а не только сгенерированный документ.

## 9. Known limitations

Публичный MVP не является production-ready SaaS.

В public MVP отсутствуют:

- полноценная авторизация;
- полный RBAC;
- billing;
- production integrations;
- autonomous external actions;
- production SaaS operations.
