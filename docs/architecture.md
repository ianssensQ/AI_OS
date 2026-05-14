# AI Office OS: architecture for workshop MVP

Статус: публичная архитектура workshop MVP v2

Документ описывает минимальную open-source архитектуру AI Office OS demo:
controlled AI workflow для business task с scenario memory, plan DAG,
automation readiness, approvals, executor nodes, artifact, review, event log и
automation discovery.

## 1. Архитектурная идея

AI Office OS строится вокруг управляемой business task, а не вокруг свободного
чата. Система должна уметь:

1. Принять business request обычным языком.
2. Превратить его в structured BusinessTask.
3. Найти похожие validated scenarios.
4. Собрать или сгенерировать конкретный Plan DAG.
5. До исполнения классифицировать каждую node по automation readiness.
6. Получить plan approval и execution approval.
7. Выполнить только approved automated nodes.
8. Подсветить manual/blocked/needs input/needs tool nodes.
9. Предложить automation opportunities.
10. Создать reviewable artifact.
11. Сохранить event trace, impact summary и candidate scenario.

## 2. Принципы

### 2.1 Task-first

Главный объект системы - BusinessTask. Chat может быть способом ввода, но не
центром доменной модели.

### 2.2 Scenario memory

Scenario - validated reusable workflow. Он может появиться из reviewed
ScenarioDraft или из successful run, который пользователь подтвердил как
валидный. Scenario хранит graph, inputs, outputs, required capabilities,
approval gates, quality criteria и success signals.

### 2.3 Plan is not Scenario

Plan - конкретный DAG под текущую BusinessTask. Он может быть:

- создан из exact matched scenario;
- собран из похожих scenario fragments;
- сгенерирован engine'ом, если похожих сценариев нет.

### 2.4 Two-stage control

MVP разделяет planning и execution:

- planning: scenario retrieval, plan generation, readiness assessment,
  plan revision, plan approval;
- execution: per-node execution approval, DAG execution, blocked/manual state,
  artifact generation.

### 2.5 Graph-visible workflow

Пользователь должен видеть scenario graph, plan graph и run graph: nodes,
dependencies, statuses, approvals, inputs, outputs, manual/blocked areas и
automation candidates.

### 2.6 Strict approval

Plan и task nodes нельзя исполнять без approval. Batch approval допустим для
demo, но пользователь должен видеть, какие nodes будут запущены и почему они
считаются ready.

### 2.7 Executor abstraction

Node описывает required work and capabilities, а не конкретного vendor. LLM,
agent worker, research adapter, integration adapter, human и approval gate
подключаются через executor registry.

### 2.8 Traceable events

Важные действия фиксируются в event log: task creation, scenario retrieval,
plan generation, readiness assessment, approvals, execution, artifact, review,
automation suggestion, candidate scenario.

## 3. Слои системы

```text
UI
  Workspace shell
  Prompt-first task intake
  Structured task card
  Scenario search results
  Scenario graph view
  Plan graph view
  Readiness matrix
  Run graph view
  Approval panel
  Artifact viewer
  Review form
  Automation opportunity map
  Event log
  Impact summary

Backend API
  Session service
  Task service
  Scenario service
  Scenario retrieval service
  Plan service
  Readiness service
  Approval service
  Scenario run service
  Executor service
  Artifact service
  Automation suggestion service
  Event service
  Impact service

AI Orchestration
  Scenario Creation Engine
  Plan Engine
  Scenario matcher
  Graph composer
  Plan graph validator
  Readiness classifier
  DAG runner
  Executor registry
  Capability/skill package registry
  LLM provider abstraction
  Agent worker adapter
  Research adapter/degraded mode
  Result parser

Data
  Supabase PostgreSQL
  Demo seed data
  Scenario memory
  Embeddings/search index
  Artifact payloads
  Event log tables
```

## 4. Frontend

Публичный MVP использует React, Vite, TypeScript, Tailwind CSS и shadcn/ui.

Минимальные screens/areas:

- workspace-first dashboard;
- task list;
- prompt-first task intake;
- structured task card;
- scenario match/composition view;
- scenario graph;
- plan graph;
- readiness matrix;
- run graph;
- approval panel;
- artifact viewer;
- review form;
- automation opportunity map;
- event log;
- impact summary;
- settings/session state.

Frontend не должен выглядеть как landing page. Первый экран - рабочее
пространство demo-продукта в стиле visual control plane: видны tasks, statuses,
approvals, graph, activity, artifacts и automation opportunities.

Frontend может переиспользовать существующие visual control-plane
patterns/components для workspace shell, sidebar, breadcrumbs, right inspector
panel, view tabs, entity rows, status badges, graph node cards, artifact viewer,
review timeline, event log and automation map. При этом source of truth остается
в backend: `Scenario`, `Plan`, `Run`, `Node`, `Artifact`, `Approval`, `Event` and
`AutomationSuggestion` приходят во frontend через graph/view DTOs и frontend
view-model adapters. UI adapter не должен менять domain lifecycle, statuses или
approval semantics.

## 5. Backend

Backend использует FastAPI.

Минимальные modules:

- `sessions` - isolated demo sessions and limits;
- `tasks` - create/read/normalize business tasks;
- `scenarios` - validated scenarios, versions and candidate scenarios;
- `scenario_drafts` - scenario draft/review/activation path;
- `scenario_retrieval` - semantic/metadata/graph search;
- `plans` - plan generation, revision and storage;
- `plan_tasks` - nodes, dependencies, capabilities and statuses;
- `readiness` - automation readiness classification;
- `approvals` - approve/reject plan and task nodes;
- `runs` - ScenarioRun lifecycle and DAG execution;
- `executors` - executor registry and adapters;
- `artifacts` - artifact persistence and review;
- `research` - research with degraded mode;
- `automation_suggestions` - automation discovery recommendations;
- `events` - event log;
- `impact` - expected/proxy impact summary;
- `health` - service health.

## 6. AI orchestration

В demo нужен Scenario Creation Engine, Plan Engine, Readiness Classifier и DAG
Runner. Современные agentic primitives используются как инженерная дисциплина:
graph runtime, tool adapters, tracing, human-in-the-loop, executor boundaries и
skill-like capability packages. Это не меняет продуктовую модель: Scenario -
reusable business workflow, Plan - текущий DAG, Run - фактическое исполнение.

### 6.1 Scenario Creation Engine

В MVP engine:

1. Создает или адаптирует ScenarioDraft.
2. Описывает inputs, nodes, dependencies, approval gates, required
   capabilities and artifacts.
3. Может использовать LLM structured output and research.
4. Позволяет human review/activation.
5. Может превратить successful run в CandidateScenario.
6. Не является полноценным marketplace/builder.

### 6.2 Scenario Retrieval

Scenario search должен быть гибридным:

- semantic search по embedding business task + scenario description;
- metadata filters: domain, output type, required capabilities, integrations;
- graph similarity: node types, dependencies, artifact shape;
- success score: review score, run count, failure modes.

Результаты:

```text
exact match -> propose scenario
partial match -> compose plan from scenarios/fragments
no match -> generate new plan/draft
```

### 6.3 Plan Engine

Plan Engine получает BusinessTask, workspace context и scenario candidates.
Возвращает Plan DAG:

- nodes;
- dependencies;
- expected inputs/outputs;
- assumptions;
- missing context;
- risks;
- cost/time estimates;
- required capabilities;
- proposed executors;
- automation readiness pre-check.

Если пользователь rejected plan, создается PlanRevision. Старые версии остаются
в истории.

### 6.4 Readiness Classifier

Readiness classifier должен быть rules-first. LLM может помогать объяснять
решение или предлагать reasoning, но итоговый статус не должен зависеть только
от свободного LLM judgement.

Для каждой node classifier определяет:

- все ли inputs доступны;
- есть ли tools/integrations;
- есть ли external action;
- есть ли риск irreversible action;
- можно ли проверить output;
- нужен ли approval;
- можно ли выполнить автономно;
- существует ли executor или capability package с нужными capabilities.

Минимальные readiness statuses:

- `autonomous_ready`;
- `needs_approval`;
- `needs_input`;
- `needs_tool_connection`;
- `manual_only`;
- `blocked`;
- `automation_candidate`.

Минимальный результат классификации:

- readiness status;
- machine-checkable reasons;
- missing inputs/tools/credentials;
- risk and approval notes;
- suggested executor binding;
- output verification hint;
- user-facing explanation.

### 6.5 Executor Registry

Executor registry связывает node capabilities с конкретным executor.

Минимальные executor classes:

- `llm_structured`;
- `research_adapter`;
- `agent_worker`;
- `integration_adapter`;
- `human`;
- `approval_gate`;
- `artifact_builder`.

`agent_worker` может быть Codex/Claude/OpenClaw-like adapter. В MVP external
production actions не выполняются автоматически; такие nodes становятся
automation candidates или blocked nodes.

Capability/skill package - это повторяемый набор инструкций, schemas,
checklists, scripts/templates или tool bindings для одного типа node. Он не
является Scenario. Scenario описывает бизнес-процесс, а capability/skill
package помогает executor выполнить отдельный шаг, например research summary,
content calendar, email sequence, automation blueprint или artifact assembly.

Executor selection flow:

```text
PlanTask required capabilities
-> available inputs/tools/credentials
-> risk and approval policy
-> executor registry lookup
-> optional capability/skill package binding
-> readiness status + proposed executor
```

Если подходящий executor отсутствует, node не ломает planning: она становится
`needs_tool_connection`, `manual_only`, `blocked` или `automation_candidate` с
понятной причиной.

### 6.6 DAG Runner

ScenarioRunner:

1. Получает approved Plan.
2. Создает ScenarioRun и RunNodes.
3. Запускает approved automated nodes по dependencies.
4. Параллелит независимые ready nodes.
5. Skips manual/blocked nodes with reason.
6. Waits for inputs/tool connection where possible.
7. Saves node outputs and metadata.
8. Создает artifact package.
9. Записывает events and impact summary.

Внутри можно использовать LangGraph или совместимый graph/workflow runtime.

### 6.7 Research Node Contract

Research node является отдельным RunNode, а не скрытой частью генерации
artifact.

Минимальный output:

- query/context;
- source references;
- summary;
- assumptions;
- confidence;
- freshness note;
- degraded flag and reason.

Если external research недоступен, runner сохраняет `research.degraded`, снижает
confidence и передает artifact builder явный список missing sources. Artifact не
должен маскировать degraded research под полноценный market research.

### 6.8 Automation Blueprint Contract

Automation suggestion в MVP должна быть recommendation-only, но достаточно
actionable.

Для каждой candidate/manual/blocked node suggestion должна содержать:

- why not automated now;
- required inputs/tools/credentials;
- suggested path: n8n workflow, MCP/tool adapter, API integration, document
  template or manual fallback;
- risk/approval policy;
- expected time saved or proxy impact;
- next implementation step.

Suggestion не меняет execution policy и не выполняет production action.

## 7. Доменная модель MVP

Минимальные entities:

| Entity | Purpose |
| --- | --- |
| `Workspace` | Demo workspace or future company workspace. |
| `DemoSession` | Participant isolation without full auth. |
| `User` | Logical demo user. |
| `BusinessTask` | Main managed business request. |
| `Scenario` | Validated reusable workflow. |
| `ScenarioDraft` | Draft scenario before review/activation. |
| `ScenarioVersion` | Approved immutable scenario version. |
| `ScenarioCandidate` | Successful run proposed for reuse. |
| `ScenarioNode` | Reusable node in scenario graph. |
| `ScenarioFragment` | Reusable partial workflow segment. |
| `ScenarioMatch` | Result of scenario retrieval. |
| `Plan` | Concrete DAG for a task. |
| `PlanRevision` | Revision of rejected/edited plan. |
| `PlanTask` | Plan node with dependencies, capabilities, status and approval. |
| `ReadinessAssessment` | Automation readiness for a PlanTask. |
| `ExecutorBinding` | Proposed executor/capability binding for a node. |
| `ScenarioRun` | Concrete execution of approved plan. |
| `RunNode` | Runtime node status/output. |
| `Approval` | Human decision for plan/task/action. |
| `Artifact` | Result of execution. |
| `Review` | Human review of artifact. |
| `Event` | Trace entry in lifecycle. |
| `ResearchRun` | Research summary, sources and degraded state. |
| `AutomationSuggestion` | Recommendation for manual/non-automated node. |
| `ImpactMetric` | Expected/proxy impact metric. |
| `CostTimeEstimate` | Estimated cost/time before or during run. |

Core relationships:

```text
Workspace 1 -> many DemoSessions
Workspace 1 -> many BusinessTasks
Workspace 1 -> many Scenarios
BusinessTask 1 -> many ScenarioMatches
BusinessTask 1 -> many Plans
Plan 1 -> many PlanRevisions
Plan 1 -> many PlanTasks
PlanTask 1 -> 1 ReadinessAssessment
PlanTask 1 -> many Approvals
BusinessTask 1 -> many ScenarioRuns
ScenarioRun 1 -> many RunNodes
RunNode 1 -> many AutomationSuggestions
BusinessTask 1 -> many Artifacts
Artifact 1 -> many Reviews
BusinessTask 1 -> many Events
ScenarioRun 0..1 -> ScenarioCandidate
```

## 8. Statuses

Minimal BusinessTask statuses:

- `draft`;
- `structured`;
- `scenario_matching`;
- `planning`;
- `awaiting_plan_approval`;
- `plan_needs_revision`;
- `approved`;
- `awaiting_execution_approval`;
- `running`;
- `blocked`;
- `artifact_ready`;
- `reviewed`;
- `completed`;
- `failed`.

Minimal Plan statuses:

- `draft`;
- `ready_for_review`;
- `needs_revision`;
- `approved`;
- `rejected`;
- `superseded`.

Minimal node statuses:

- `pending`;
- `pending_approval`;
- `approved`;
- `rejected`;
- `needs_input`;
- `needs_tool_connection`;
- `blocked`;
- `manual`;
- `automation_candidate`;
- `running`;
- `completed`;
- `failed`;
- `skipped`.

Readiness statuses:

- `autonomous_ready`;
- `needs_approval`;
- `needs_input`;
- `needs_tool_connection`;
- `manual_only`;
- `blocked`;
- `automation_candidate`.

Approval statuses:

- `pending`;
- `approved`;
- `rejected`;
- `changes_requested`.

## 9. Primary MVP scenario

Основной demo workflow: `gtm_launch`.

Минимальный graph:

- context review;
- missing context check;
- scenario search;
- competitor/trend research;
- audience pain analysis;
- GTM strategy framing;
- content plan;
- email sequence draft;
- publication checklist;
- measurement plan;
- automation opportunity map;
- artifact review;
- feedback capture;
- candidate scenario save.

`content_plan` является первым validated scenario/fragment внутри `gtm_launch`.

Research обязателен. Если external research недоступен, run должен показать
degraded mode, missing sources and assumptions.

## 10. Event log

Минимальные events:

- `session.created`;
- `task.created`;
- `task.structured`;
- `scenario.match_started`;
- `scenario.match_completed`;
- `scenario.draft_created`;
- `scenario.activated`;
- `scenario.selected`;
- `plan.generated`;
- `plan.readiness_assessed`;
- `plan.approved`;
- `plan.revision_requested`;
- `plan.revised`;
- `plan_task.approved`;
- `plan_task.rejected`;
- `execution.approved`;
- `execution.started`;
- `run_node.started`;
- `run_node.completed`;
- `run_node.blocked`;
- `research.completed`;
- `research.degraded`;
- `automation_suggestion.created`;
- `artifact.created`;
- `artifact.reviewed`;
- `impact.summary_created`;
- `scenario.candidate_created`;
- `task.completed`.

## 11. Data storage

Для deployed demo используется Supabase PostgreSQL.

Для scenario retrieval нужен минимальный search layer. В MVP допустимо хранить
embeddings/metadata в Supabase и делать простой hybrid scoring на backend.

Для CI/test режима допустим in-memory repository, чтобы проверки не зависели от
внешних сервисов.

## 12. Deployment

Рекомендуемая схема:

- frontend: Vercel or equivalent;
- backend: hosted FastAPI на Render/Fly/Railway or equivalent;
- database/storage: Supabase;
- checks: GitHub Actions;
- auto-deploy из main/release branch.

Hosted demo:

- без полноценной auth;
- с isolated workspace/session для каждого участника;
- с server-side LLM key;
- с per-session limits.

## 13. Критерии готовности architecture slice

Architecture slice готов, когда:

- можно создать isolated session;
- можно создать и структурировать business task;
- можно найти похожий scenario или создать draft/plan;
- можно построить Plan DAG;
- каждая node имеет readiness assessment;
- rejected plan можно отправить на revision;
- plan и nodes нельзя исполнить без approval;
- approved automated nodes выполняются;
- independent ready nodes могут выполняться параллельно;
- manual/blocked nodes видны с reason;
- automation suggestions создаются для candidate nodes;
- artifact создается и review'ится;
- event log показывает ключевые шаги;
- impact summary виден;
- successful run может стать ScenarioCandidate;
- проект можно запустить локально по `docs/setup.md`;
- demo можно задеплоить.
