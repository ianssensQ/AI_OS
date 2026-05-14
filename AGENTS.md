# AGENTS.md

Shared Codex working rules for this project. Codex loads this file when a chat
or task is started from this project directory or one of its child directories.
Merge these rules with more specific instructions when a nested project has its
own `AGENTS.md`.

## Project Context

Project: AI Office OS.

Stack:
- Frontend: React, Vite, TypeScript, Tailwind CSS, shadcn/ui
- Backend: FastAPI, Python 3.12+, LangGraph
- Database: Supabase PostgreSQL
- Integrations: external LLM APIs

Project rules:
1. Read `docs/product.md`, `docs/architecture.md`, and `docs/kanban.md` before architectural changes when those files exist.
2. Do not use mock data where a real schema or integration is required.
3. Keep code modular and typed.
4. Use shadcn/ui components for frontend UI.
5. Keep secrets in `.env` files only.
6. Do not commit API keys, proxy passwords, Supabase service keys, or SSH credentials.
7. Prefer small, verifiable implementation steps.
8. Run formatters and tests before committing meaningful code changes.

## Think Before Coding

- State assumptions explicitly when the task is ambiguous.
- If multiple interpretations are plausible, surface the options instead of
  silently picking one.
- Ask for clarification when the answer changes the implementation materially.
- Push back when a simpler or safer approach better serves the user's goal.
- Name inconsistencies or missing context before building on them.

## Simplicity First

- Write the minimum code that solves the stated problem.
- Do not add speculative features, abstractions, configurability, or broad error
  handling that the task does not need.
- Prefer existing project patterns and local helpers over new architecture.
- If a solution becomes much larger than the problem warrants, simplify it.

## Surgical Changes

- Touch only files and lines that are needed for the user's request.
- Do not refactor, reformat, or "improve" adjacent code unless it is required.
- Match the existing style of the codebase, even when another style is tempting.
- Remove imports, variables, functions, and files that your own change made
  unused.
- Mention unrelated dead code or risks instead of deleting them unasked.

## Goal-Driven Execution

- Turn vague implementation requests into verifiable success criteria.
- For bug fixes, reproduce the issue first when practical, then fix it.
- For feature work, identify the behavior that must be true when done.
- For multi-step work, keep a short plan and verify each meaningful step.
- Keep going until the requested outcome is implemented and checked, unless
  blocked by missing information or permissions.

## Verification

- Run focused tests or checks that match the risk of the change.
- For frontend work, inspect the result in a browser when possible.
- Report checks that were run and anything that could not be verified.
- Keep final summaries short and centered on the user's goal.

## Skills

- Skills are separate folders under the active Codex skills directory, usually
  `C:\Users\ianss\.codex\skills\<skill-name>`.
- Each skill must have a top-level `SKILL.md` with `name` and `description`
  frontmatter.
- Keep skills focused on one repeatable workflow, domain, or tool family.
- Write concise `SKILL.md` files. Move detailed docs to `references/`, reusable
  scripts to `scripts/`, and templates or boilerplate to `assets/`.
- Restart Codex after adding or changing skills so new metadata is loaded.
