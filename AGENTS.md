# AI Office OS Guidelines

Project: AI Office OS.

Stack:
- Frontend: React, Vite, TypeScript, Tailwind CSS, shadcn/ui
- Backend: FastAPI, Python 3.12+, LangGraph
- Database: Supabase PostgreSQL
- Integrations: n8n, external LLM APIs

Rules:
1. Read `docs/product.md`, `docs/architecture.md`, and `docs/kanban.md` before architectural changes when those files exist.
2. Do not use mock data where a real schema or integration is required.
3. Keep code modular and typed.
4. Use shadcn/ui components for frontend UI.
5. Keep secrets in `.env` files only.
6. Do not commit API keys, proxy passwords, Supabase service keys, or private SSH credentials.
7. Prefer small, verifiable implementation steps.
8. Run formatters and tests before committing meaningful code changes.
