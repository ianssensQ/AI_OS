# DOC4 v1.3 — AI Office OS: пошаговый план сборки

Документ описывает порядок подготовки инфраструктуры и разработки AI Office OS с использованием OpenAI Codex Desktop, терминала, IDE и GitHub.

План рассчитан на работу из РФ и учитывает возможные блокировки зарубежных API.

***

## Фаза 0: Инфраструктура и обход блокировок

OpenAI, Anthropic, Supabase и другие зарубежные сервисы могут ограничивать доступ с российских IP-адресов. Поэтому инфраструктура разделяется на два сервера:

- **Основной сервер приложения** — размещение AI Office OS: backend, frontend, n8n, Docker, сервисы агентов и рабочие процессы.
- **Прокси-сервер** — отдельный зарубежный сервер для доступа к OpenAI, Anthropic, Supabase и другим зарубежным API.

Основной провайдер для старта: **Aeza**.

### Шаг 1: Серверы Aeza

1. Зарегистрировать аккаунт в **Aeza**.
2. Создать **основной сервер приложения в Москве**:
   - ОС: **Ubuntu 24.04**
   - CPU: **4 vCPU**
   - RAM: **8 GB**
   - Диск: **60 GB SSD/NVMe или больше**
   - Назначение: запуск backend, frontend, n8n, Docker, агентов и рабочих процессов.
3. Создать **отдельный прокси-сервер в Вене**:
   - ОС: **Ubuntu 24.04**
   - Тариф: самый дешевый **Shared**-тариф для старта.
   - Подходящий вариант: **VIES-1** — 1 ядро, 2 GB RAM, 30 GB NVMe.
   - Назначение: только VPN/прокси-мост для доступа к зарубежным API.
   - При нехватке памяти или нагрузки можно перейти на VIES-2.
4. После создания каждого сервера сохранить:
   - IP-адрес сервера
   - root-пароль или SSH-ключ
   - локацию сервера
   - назначение сервера: `app-server-moscow` или `proxy-server-vienna`

### Где выполняются команды

- **Локальный компьютер** используется только для подключения к удаленным серверам:
  - Windows: **WSL Terminal** / Ubuntu в WSL
  - macOS: **Terminal** или iTerm2
- **Основной сервер в Москве** используется для развертывания самого приложения.
- **Прокси-сервер в Вене** используется для установки 3X-UI и создания HTTP/SOCKS5 прокси.

### Шаг 2: Настройка венского прокси-сервера

1. Открыть локальный терминал:
   - Windows: WSL Terminal / Ubuntu в WSL
   - macOS: Terminal или iTerm2
2. Подключиться по SSH именно к **прокси-серверу в Вене**:
   ```bash
   ssh root@IP_АДРЕС_ПРОКСИ_СЕРВЕРА_В_ВЕНЕ
   ```
3. Если появится вопрос `Are you sure you want to continue connecting?`, ввести:
   ```bash
   yes
   ```
4. После успешного входа команды выполняются уже **на прокси-сервере Aeza в Вене**, внутри Ubuntu 24.04.
5. Обновить систему на прокси-сервере:
   ```bash
   apt update && apt upgrade -y
   ```
6. Установить 3X-UI на этом же венском прокси-сервере:
   ```bash
   bash <(curl -Ls https://raw.githubusercontent.com/mhsanaei/3x-ui/master/install.sh)
   ```
7. После установки открыть панель 3X-UI в браузере на локальном компьютере по адресу, который покажет установщик.
8. В панели 3X-UI создать HTTP/SOCKS5 прокси.
9. Сохранить данные прокси:
   ```text
   IP:PORT:LOGIN:PASS
   ```

Этот прокси будет использоваться backend-приложением и локальными инструментами разработки для доступа к зарубежным API через зарубежный IP.

### Шаг 3: База данных Supabase

1. Открыть [Supabase](https://supabase.com) через VPN или через настроенный прокси.
2. Авторизоваться через GitHub.
3. Создать новую организацию и проект.
4. Выбрать европейский регион, например Frankfurt.
5. В настройках проекта скопировать:
   - `Project URL`
   - `anon public key`
   - `service_role secret`
   - `Connection string (URI)` из раздела Database Settings
6. `service_role secret` хранить только в `.env` и не публиковать в GitHub.

***

## Фаза 1: Рабочее окружение

Работа выполняется в Codex Desktop с локальной папкой проекта, открытой в IDE.

### Шаг 1: Базовые программы

На локальном компьютере должны быть установлены:

1. **Git** — контроль версий и работа с GitHub.
2. **VS Code** или другая IDE — просмотр и редактирование файлов проекта.
3. **Node.js 20+** — frontend и JavaScript-инструменты.
4. **Python 3.11 или 3.12** — backend и агентская логика.
5. **Docker Desktop** — локальный запуск контейнеров, если потребуется.
6. **WSL Ubuntu** — для Windows-среды разработки.

### Шаг 2: Подготовка проекта

Работа ведется в локальной папке проекта, открытой одновременно в:

- Codex Desktop
- IDE
- Git-репозитории

Рекомендуемая структура:

```text
ai-office-os/
  docs/
    product.md
    architecture.md
    kanban.md
    instruction.md
  frontend/
  backend/
  docker-compose.yml
  AGENTS.md
```

### Шаг 3: AGENTS.md

В корне проекта создать файл `AGENTS.md`. Это инструкция для Codex по правилам разработки проекта.

```markdown
# AI Office OS Guidelines

Project: AI Office OS.

Stack:
- Frontend: React, Vite, TypeScript, Tailwind CSS, shadcn/ui
- Backend: FastAPI, Python 3.11+, LangGraph
- Database: Supabase PostgreSQL
- Integrations: n8n, external LLM APIs

Rules:
1. Read `docs/product.md`, `docs/architecture.md`, and `docs/kanban.md` before architectural changes.
2. Do not use mock data where a real schema or integration is required.
3. Keep code modular and typed.
4. Use shadcn/ui components for frontend UI.
5. Keep secrets in `.env` files only.
6. Do not commit API keys, proxy passwords, or Supabase service keys.
7. Prefer small, verifiable implementation steps.
```

***

## Фаза 2: Frontend

Цель фазы: создать базовый интерфейс AI Office OS вместо использования Lovable.

### Первый запрос в Codex Desktop

```text
Прочитай файлы из папки docs. Нужно начать с frontend.

Инициализируй проект React + Vite + TypeScript в папке frontend.
Установи Tailwind CSS и shadcn/ui.
Настрой react-router-dom.

Создай базовый Layout:
- левый sidebar
- страницы Dashboard, Agents, Companies, Settings
- темная рабочая тема

Пока не добавляй бизнес-логику. Нужны пустые страницы, навигация и аккуратная структура проекта.
```

### Второй запрос: Dashboard

```text
Создай страницу Dashboard.

Подключи Recharts.
Сделай сетку с KPI-карточками:
- Total Leads
- API Spend
- Active Agents

Добавь график Revenue / Expenses.
Пока можно использовать временные данные, но подготовь структуру для будущих API-запросов.
Дизайн должен быть темным, рабочим и аккуратным.
```

### Третий запрос: Kanban

```text
Создай страницу Kanban на основе docs/kanban.md.

Используй библиотеку @hello-pangea/dnd.
Сделай 5 колонок:
- Backlog
- In Progress
- Review
- Done
- Blocked

Реализуй drag-and-drop карточек.
В карточках должны быть теги, исполнитель и приоритет.
```

### Проверка frontend

```bash
cd frontend
npm run dev
```

Открыть в браузере:

```text
http://localhost:5173
```

***

## Фаза 3: Backend

Цель фазы: создать backend на FastAPI и подготовить подключение к Supabase.

### Первый запрос в Codex Desktop

```text
Создай папку backend.

Инициализируй проект FastAPI.
Создай requirements.txt с зависимостями:
- fastapi
- uvicorn
- supabase
- pydantic
- langgraph
- langchain-anthropic

Создай main.py с тестовым health-check endpoint.
Добавь структуру для config.py и .env.example.
```

### Схема базы данных

```text
Изучи docs/architecture.md.

Создай SQL-скрипт schema.sql для Supabase.
Нужны таблицы:
- companies
- products
- agents
- tasks
- artifacts
- knowledge_items
- agent_runs

Добавь индексы и подготовь pgvector для knowledge_items.
```

SQL-скрипт выполнить в Supabase через SQL Editor.

### Интеграция Supabase

```text
Создай в backend базовый модуль подключения к Supabase через официальный Python SDK.

Настройки должны браться из переменных окружения:
- SUPABASE_URL
- SUPABASE_ANON_KEY
- SUPABASE_SERVICE_ROLE_KEY
- DATABASE_URL

Добавь CRUD endpoints для tasks.
```

***

## Фаза 4: Агенты и LangGraph

Цель фазы: реализовать основу агентской системы.

### Supervisor

```text
Прочитай docs/product.md и docs/architecture.md.

Реализуй backend/graphs/supervisor.py с использованием LangGraph.
Создай AIOfficeState через TypedDict.
Создай базовый router node, который принимает текстовую задачу и возвращает департамент или тип агента для выполнения.
```

### Трекинг стоимости

```text
Реализуй систему CostTracker.

Каждый вызов LLM должен записываться в таблицу agent_runs:
- agent_id
- provider
- model
- input_tokens
- output_tokens
- estimated_cost
- created_at
```

### Использование прокси в backend

```text
В backend/config.py настрой переменные окружения для прокси:
- HTTP_PROXY
- HTTPS_PROXY

LLM-клиенты OpenAI и Anthropic должны использовать прокси из окружения, если он задан.
Добавь пример в .env.example.
```

***

## Фаза 5: Интеграции и n8n

n8n используется как визуальный слой интеграций: Telegram, Notion, webhooks и внешние сервисы.

### Docker Compose

```text
Сгенерируй docker-compose.yml в корне проекта.

Он должен поднимать n8n локально на порту 5678.
Добавь volume для хранения данных n8n.
Добавь .env.example с базовыми переменными n8n.
```

Запуск:

```bash
docker compose up -d
```

Открыть:

```text
http://localhost:5678
```

### Инструмент для webhook

```text
Создай LangChain tool в backend/tools/n8n_tools.py.

Инструмент должен отправлять POST-запрос на n8n webhook с результатом задачи агента.
Webhook URL должен браться из переменной окружения N8N_WEBHOOK_URL.
```

***

## Фаза 6: Полный цикл e2e

Цель фазы: связать frontend, backend, Supabase, LangGraph и n8n.

1. В frontend `.env` указать:
   ```text
   VITE_API_URL=http://localhost:8000
   ```
2. Запустить backend:
   ```bash
   cd backend
   uvicorn main:app --reload
   ```
3. Запустить frontend:
   ```bash
   cd frontend
   npm run dev
   ```
4. Создать задачу на Kanban-доске.
5. Проверить, что frontend отправляет POST-запрос в FastAPI.
6. Проверить, что backend запускает LangGraph-процесс.
7. Добавить SSE или WebSocket для статусов выполнения:
   - `Agent started`
   - `Scenario in progress`
   - `Artifact created`
   - `Task completed`

***

## Рабочий цикл

Рекомендуемый цикл разработки:

1. Открыть проект в Codex Desktop и IDE.
2. Выбрать маленькую задачу на 1-3 файла.
3. Передать задачу в Codex Desktop.
4. Проверить изменения в IDE.
5. Запустить локальные проверки.
6. Исправить ошибки через новый запрос в Codex Desktop.
7. После стабильного результата выполнить commit и push в GitHub.

Пример запроса:

```text
Реализуй функциональность добавления новой компании на frontend и backend.
Обнови схему базы данных, если это необходимо.
Сохрани изменения маленькими и проверь, что существующие endpoints не сломаны.
```

Главный принцип: проект собирается небольшими проверяемыми шагами. Один запрос в Codex Desktop должен закрывать понятный кусок работы, а не все приложение сразу.
