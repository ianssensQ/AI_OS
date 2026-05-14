# AI Office OS: public workshop MVP roadmap

Статус: публичный roadmap workshop MVP v2

Roadmap описывает путь к deployed demo для DataFest/ODS мастер-класса. Он
покрывает open-source workshop MVP с новой продуктовой логикой:

```text
business request
-> structured task
-> scenario retrieval
-> plan DAG
-> automation readiness
-> approvals
-> executor-based run
-> artifact + automation map
-> review
-> candidate scenario
```

## M0. Documentation And Public Boundary

Цель: привести public/private docs, README и task queue к единой модели MVP.

Результат:

- public product/architecture/roadmap/tasks/setup синхронизированы;
- private docs в `docs_ru/` описывают тот же core model;
- README не противоречит docs;
- `.env.example` не содержит secrets;
- Ralph/Codex loop читает актуальные docs;
- `tasks.json` соответствует `docs/kanban.md`.

## M1. Domain Foundation And Backend Skeleton

Цель: заложить backend вокруг BusinessTask, Scenario memory, Plan DAG и
automation readiness.

Результат:

- FastAPI skeleton;
- health endpoint;
- domain schemas/statuses;
- Plan/PlanRevision/PlanTask models;
- Scenario/ScenarioDraft/ScenarioVersion/ScenarioCandidate models;
- readiness and executor binding enums;
- repository/service interfaces;
- event writer interface;
- базовые tests.

## M2. Supabase Data Layer And Demo Isolation

Цель: подготовить persistency для deployed demo и scenario memory.

Результат:

- schema/migrations for workspace/session isolation;
- tables для tasks, scenarios, drafts, versions, fragments, matches,
  candidates, plans, plan revisions, runs, approvals, artifacts, reviews,
  events, research, automation suggestions, impact metrics;
- embeddings/metadata fields for scenario retrieval;
- Supabase repository;
- in-memory repository for CI/tests;
- demo seed.

## M3. Scenario Engine And Executor Foundation

Цель: создать engine, который умеет проектировать workflows и привязывать nodes
к исполнителям через capabilities. SOTA agentic подходы используются как
внутренняя инженерная дисциплина: executor boundaries, graph runtime, tracing,
human-in-the-loop и skill-like capability packages, а не как маркетинговый слой.

Результат:

- LLM provider abstraction;
- structured extraction для task intake;
- Scenario Creation Engine;
- scenario graph builder;
- executor registry;
- capability/skill package contract для повторяемых node-level сценариев
  исполнения;
- executor adapter contract for LLM/research/agent/human/approval/artifact;
- degraded result shapes;
- event logging around engine steps.

## M4. Scenario Memory, Retrieval And First Validated Workflows

Цель: научить систему искать похожие scenarios и подготовить убедительный demo
workflow.

Результат:

- scenario retrieval service;
- semantic + metadata + graph scoring;
- `content_plan` as first validated scenario/fragment;
- `gtm_launch` as primary end-to-end demo workflow;
- scenario match explanations;
- quality/evaluation criteria;
- demo company context and sample task;
- explicit seed-library strategy: small number of high-quality scenarios now,
  with a clear path to expand scenario memory into multiple business domains.

## M5. Plan Engine, Readiness And Approvals

Цель: превратить task + scenario matches + context в Plan DAG до запуска
execution.

Результат:

- prompt-first task API;
- task normalization and missing-input questions;
- plan generation/composition;
- plan revision loop after reject;
- PlanTask dependencies;
- rules-first automation readiness classifier with LLM-assisted explanation
  only;
- scenario/plan/run graph DTOs;
- plan approval;
- per-node execution approval;
- event log for decisions.

## M6. DAG Runner, Research, Artifacts And Trace

Цель: выполнить approved run и сохранить проверяемую историю.

Результат:

- ScenarioRun lifecycle;
- DAG execution only for approved automated nodes;
- parallel execution for independent ready nodes;
- manual/blocked node handling;
- visible competitor/trend research node with sources, assumptions, confidence
  and degraded mode;
- node outputs and metadata;
- GTM artifact package;
- artifact review;
- full event trace.

## M7. Automation Discovery, Impact And Scenario Learning

Цель: показать killer feature: automation discovery поверх подробного плана.

Результат:

- manual/non-automated node detection;
- automation suggestion model;
- automation opportunity map;
- actionable n8n/MCP/API/document/manual fallback blueprints with required
  inputs, credentials/tools, risks and approval policy;
- impact summary with proxy metrics, assumptions and confidence;
- successful run -> ScenarioCandidate;
- explicit no-production-actions boundary.

## M8. Frontend Control Plane

Цель: создать рабочий UI для visual control plane.

Результат:

- Vite/React/TypeScript/Tailwind/shadcn app;
- workspace shell with sidebar, breadcrumb/top context, main content, right
  inspector panel and responsive view tabs;
- reusable visual control-plane patterns/components for sidebar navigation,
  breadcrumbs, inspector, page tabs, entity rows, status badges, artifact
  viewer, timeline, review/comments, graph node cards and empty/skeleton
  states;
- graph/view DTO adapter boundary so backend Scenario/Plan/Run/Node/Artifact
  lifecycle remains source of truth;
- workspace-first layout;
- session bootstrap;
- prompt-first task intake;
- structured task card;
- scenario match view;
- scenario/plan/run graph views;
- custom DAG graph renderer fed by graph/view DTOs;
- readiness matrix;
- approval queue/list/detail UI;
- artifact/review timeline UI;
- automation opportunity map built from automation suggestion DTOs;
- event log fed by backend events;
- impact summary;
- empty/loading/error/quota/degraded states.

## M9. Deployed Demo, CI/CD And Workshop Polish

Цель: подготовить public demo к мастер-классу.

Результат:

- frontend deploy;
- backend deploy;
- Supabase env;
- server-side LLM key;
- session limits;
- GitHub Actions checks;
- smoke checks for full flow;
- 5-7 minute walkthrough;
- fallback plan for research/tool failures;
- known limitations;
- walkthrough proof checklist: graph, approvals, readiness, sources, automation
  map and scenario reuse must be visible so the demo does not collapse into
  prompt-to-document.

## Beyond Public MVP

Любые возможности за пределами workshop demo оформляются отдельным roadmap
после завершения public MVP и не должны блокировать мастер-класс:

- production RBAC;
- billing;
- scenario marketplace;
- real production integrations;
- autonomous external actions;
- commercial delivery workflow.
