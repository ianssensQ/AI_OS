# AI Office OS: public MVP task cards

Статус: публичная атомарная нарезка workshop MVP v2

Задачи идут в порядке `docs/roadmap.md`. Каждая task card должна быть достаточно
маленькой для одного Codex/Ralph iteration. Этот файл содержит public workshop
MVP scope с новой моделью: scenario memory, Plan DAG, automation readiness,
executor registry и automation discovery.

## M0. Documentation And Public Boundary

### M0-T01. Validate source docs and workshop scope

Status: done

Depends on: none

Scope:

- align product, roadmap and task docs around workshop MVP;
- separate current MVP scope from later work;
- remove contradictions between docs.

Acceptance criteria:

- product docs explain the MVP clearly;
- roadmap explains implementation sequence;
- tasks follow roadmap order.

### M0-T02. Update public product document

Status: done

Depends on: M0-T01

Scope:

- update `docs/product.md` as workshop MVP spec;
- keep only open-source scope;
- describe scenario memory, Plan DAG, readiness, approvals, artifact, event log,
  automation discovery and impact summary;
- move out-of-scope items to non-goals.

Acceptance criteria:

- public product doc contains no internal-only details;
- participant understands what the MVP does.

### M0-T03. Update public architecture document

Status: done

Depends on: M0-T01

Scope:

- update `docs/architecture.md` for workshop MVP;
- describe frontend/backend/orchestration/data modules;
- define Scenario vs Plan vs Run;
- describe executor registry, scenario retrieval and readiness classifier;
- describe MVP entity subset.

Acceptance criteria:

- architecture matches workshop MVP scope;
- old template-only scenario model is removed.

### M0-T04. Update public roadmap document

Status: done

Depends on: M0-T01

Scope:

- update `docs/roadmap.md` for phases M0-M9;
- describe only work needed for deployed workshop demo;
- include scenario retrieval, Plan Engine, readiness and automation discovery.

Acceptance criteria:

- roadmap explains what to build before deployed demo;
- public roadmap does not overpromise beyond MVP.

### M0-T05. Update public task cards

Status: done

Depends on: M0-T02, M0-T03, M0-T04

Scope:

- update `docs/kanban.md` as atomic public MVP tasks;
- preserve roadmap order;
- add acceptance criteria and check expectations.

Acceptance criteria:

- `tasks.json` can be generated from this file;
- tasks contain only public MVP scope.

### M0-T06. Sync setup, env and README

Status: done

Depends on: M0-T02

Scope:

- update README;
- update `docs/setup.md` if needed;
- update `.env.example` if needed;
- remove references to obsolete implementation instructions;
- document quality commands.

Acceptance criteria:

- README is current;
- env variables match setup docs;
- public setup does not require internal infrastructure.

### M0-T07. Prepare Ralph/Codex loop

Status: done

Depends on: M0-T05, M0-T06

Scope:

- update `scripts/ralph.sh` to read current docs;
- prepare task/progress examples;
- make Ralph JSON parsing work without Python when Node is available.

Acceptance criteria:

- Ralph does not use obsolete implementation instructions;
- first pending task comes from current MVP backlog;
- script validates with `bash -n`.

### M0-T08. Align MVP with scenario memory and readiness model

Status: done

Depends on: M0-T02, M0-T03, M0-T04, M0-T05

Scope:

- update public/private docs for Scenario as validated workflow;
- update Plan as current DAG with revision loop;
- add scenario retrieval, executor registry, readiness assessment and
  automation discovery to MVP;
- synchronize README and task queue.

Acceptance criteria:

- public and private docs use the same Scenario/Plan/Run definitions;
- tasks.json reflects the new implementation sequence.

## M1. Domain Foundation And Backend Skeleton

### M1-T01. Create core lifecycle enums

Status: pending

Depends on: M0-T08

Scope:

- task statuses;
- scenario draft/version/candidate statuses;
- plan and plan revision statuses;
- plan task/run node statuses;
- readiness statuses;
- approval statuses;
- artifact/review statuses.

Acceptance criteria:

- statuses cover MVP lifecycle;
- `Scenario`, `Plan` and `ScenarioRun` stay separate concepts;
- readiness statuses include autonomous, input, tool, manual, blocked and
  automation candidate states.

### M1-T02. Create Pydantic domain schemas

Status: pending

Depends on: M1-T01

Scope:

- Workspace;
- DemoSession;
- BusinessTask;
- Scenario;
- ScenarioDraft;
- ScenarioVersion;
- ScenarioCandidate;
- ScenarioFragment;
- ScenarioMatch;
- ScenarioNode;
- Plan;
- PlanRevision;
- PlanTask;
- ReadinessAssessment;
- ExecutorBinding;
- ScenarioRun;
- RunNode;
- Approval;
- Artifact;
- Review;
- Event.

Acceptance criteria:

- schemas are typed;
- public API does not return secrets;
- mypy/pytest pass when Python tooling is available.

### M1-T03. Create service and repository interfaces

Status: pending

Depends on: M1-T02

Scope:

- TaskRepository;
- ScenarioRepository;
- ScenarioSearchRepository;
- PlanRepository;
- RunRepository;
- ArtifactRepository;
- EventRepository;
- SessionRepository;
- AutomationSuggestionRepository.

Acceptance criteria:

- services do not depend directly on Supabase SDK;
- tests can use in-memory repositories;
- scenario retrieval can be mocked in tests.

### M1-T04. Prepare FastAPI module structure

Status: pending

Depends on: M1-T03

Scope:

- routers;
- services;
- schemas;
- settings;
- dependency injection;
- health endpoint.

Acceptance criteria:

- `/health` works;
- module names match roadmap concepts;
- `uv run pytest` passes when Python/uv are available.

### M1-T05. Implement event writer interface

Status: pending

Depends on: M1-T03

Scope:

- event type;
- payload;
- workspace/session/task links;
- append-only writer;
- events for task, scenario, plan, readiness, approval and run lifecycle.

Acceptance criteria:

- modules can write events consistently;
- focused tests cover event writing.

## M2. Supabase Data Layer And Demo Isolation

### M2-T01. Create SQL schema for workspace/session

Status: pending

Depends on: M1-T02

Scope:

- workspaces;
- demo_sessions;
- logical users;
- session limits.

Acceptance criteria:

- future records can be scoped by workspace/session;
- schema does not assume a single workspace.

### M2-T02. Create SQL schema for scenario memory

Status: pending

Depends on: M2-T01

Scope:

- scenarios;
- scenario_drafts;
- scenario_versions;
- scenario_candidates;
- scenario_fragments;
- scenario_nodes;
- scenario_matches;
- embedding/metadata fields for search.

Acceptance criteria:

- validated scenario and candidate scenario are distinct;
- retrieval metadata can be stored without external search service.

### M2-T03. Create SQL schema for task/plan/run/readiness

Status: pending

Depends on: M2-T02

Scope:

- business_tasks;
- plans;
- plan_revisions;
- plan_tasks;
- readiness_assessments;
- executor_bindings;
- scenario_runs;
- run_nodes.

Acceptance criteria:

- schema supports Plan DAG and Run graph;
- dependencies are stored explicitly;
- plan revision history is preserved.

### M2-T04. Create SQL schema for approvals/artifacts/events/impact

Status: pending

Depends on: M2-T03

Scope:

- approvals;
- artifacts;
- reviews;
- events;
- research_runs;
- automation_suggestions;
- impact_metrics;
- cost_time_estimates.

Acceptance criteria:

- artifact links to task/run/scenario;
- event log can be read by task/session;
- automation suggestions link to run nodes.

### M2-T05. Implement in-memory repositories for tests

Status: pending

Depends on: M1-T03

Scope:

- in-memory implementations of repository interfaces;
- deterministic ID/timestamp helpers where useful;
- basic CRUD/search tests.

Acceptance criteria:

- tests do not require Supabase;
- behavior mirrors service contracts.

### M2-T06. Implement Supabase repositories and demo seed

Status: pending

Depends on: M2-T04, M2-T05

Scope:

- Supabase SDK settings;
- repository implementations;
- workspace/session filters by default;
- demo workspace;
- demo company context;
- initial scenario memory seed.

Acceptance criteria:

- deployed mode can use Supabase;
- service role key does not reach frontend/logs;
- demo starts with predictable context.

## M3. Scenario Engine And Executor Foundation

### M3-T01. Implement LLM provider abstraction

Status: pending

Depends on: M1-T04

Scope:

- provider interface;
- one configured provider implementation;
- structured output parsing boundary;
- error/degraded result shape.

Acceptance criteria:

- LLM key is server-side only;
- service can be replaced in tests.

### M3-T02. Implement prompt-first task normalization

Status: pending

Depends on: M3-T01, M1-T02

Scope:

- natural language request -> structured BusinessTask;
- missing inputs;
- expected artifacts;
- success criteria;
- available tools/integrations.

Acceptance criteria:

- task card can be produced from free-form prompt;
- missing inputs are explicit and testable.

### M3-T03. Implement executor registry contract

Status: pending

Depends on: M1-T02

Scope:

- executor types;
- capability matching;
- capability/skill package binding for repeatable node-level execution;
- executor binding DTO;
- dry-run/result shapes;
- adapters for llm_structured, research_adapter, human, approval_gate and
  artifact_builder.

Acceptance criteria:

- PlanTask can reference required capabilities and proposed executor;
- Scenario remains a business workflow and capability/skill package remains a
  node execution aid;
- missing executor can be represented without breaking planning.

### M3-T04. Implement Scenario Creation Engine

Status: pending

Depends on: M3-T01, M3-T03

Scope:

- input: business task class/description;
- output: ScenarioDraft;
- nodes, dependencies, approval gates, capabilities and artifact specs;
- save draft and metadata.

Acceptance criteria:

- service returns structured draft;
- LLM failure does not break task lifecycle.

### M3-T05. Implement scenario graph builder and activation

Status: pending

Depends on: M3-T04

Scope:

- graph validation;
- human review/activation;
- create ScenarioVersion;
- write events;
- prevent rejected draft execution.

Acceptance criteria:

- only approved draft becomes active ScenarioVersion;
- activation stores immutable version.

## M4. Scenario Memory, Retrieval And First Validated Workflows

### M4-T01. Implement scenario retrieval service

Status: pending

Depends on: M2-T02, M3-T02

Scope:

- semantic scoring;
- metadata filters;
- graph-shape scoring;
- success/review scoring;
- match explanations.

Acceptance criteria:

- task can return exact/partial/no-match results;
- tests cover deterministic scoring behavior.

### M4-T02. Create `content_plan` validated scenario fragment

Status: pending

Depends on: M3-T05

Scope:

- required inputs;
- content workflow nodes;
- research requirement;
- artifact specs;
- quality criteria;
- impact metrics.

Acceptance criteria:

- `content_plan` is created through engine path;
- scenario is stored as validated version/fragment.

### M4-T03. Create `gtm_launch` primary demo workflow

Status: pending

Depends on: M4-T02

Scope:

- compose `gtm_launch` around `content_plan`;
- add market research, audience analysis, email sequence, measurement and
  automation map nodes;
- define required capabilities and manual/blocked markers.

Acceptance criteria:

- `gtm_launch` can be selected for sample task;
- graph explains why this is more than a text-generation demo;
- demo workflow visibly includes graph, approvals, readiness, sources,
  automation map and scenario reuse path.

### M4-T04. Add evaluation criteria and demo task seed

Status: pending

Depends on: M4-T03

Scope:

- sample business request;
- demo company context;
- small seed scenario library strategy;
- expected channel/period;
- artifact quality checklist;
- fallback assumptions for degraded research.

Acceptance criteria:

- demo can start without manual entry of all context;
- seed does not replace research;
- seed explains how a small MVP scenario memory can grow into more domains.

## M5. Plan Engine, Readiness And Approvals

### M5-T01. Implement task creation and scenario matching API

Status: pending

Depends on: M4-T01

Scope:

- `POST /tasks`;
- `GET /tasks`;
- `GET /tasks/{id}`;
- task normalization;
- trigger scenario matching;
- event `task.created` and `scenario.match_completed`.

Acceptance criteria:

- task can be created/read;
- frontend can show scenario match results.

### M5-T02. Implement plan generation and composition

Status: pending

Depends on: M5-T01, M4-T03

Scope:

- BusinessTask + matches + context -> Plan DAG;
- exact match path;
- partial composition path;
- generated fallback path;
- PlanTasks and dependencies.

Acceptance criteria:

- plan is created before execution;
- plan identifies source scenario/fragments per node when available.

### M5-T03. Implement automation readiness classifier

Status: pending

Depends on: M5-T02, M3-T03

Scope:

- classify PlanTasks;
- check inputs, tools, risk, approvals, output verifiability and executors;
- use rules-first checks with LLM-assisted explanation only;
- produce readiness matrix.

Acceptance criteria:

- every PlanTask has readiness assessment;
- blocked/manual/automation candidate reasons are stored;
- readiness output includes machine-checkable reasons, missing inputs/tools and
  suggested executor binding.

### M5-T04. Implement plan revision loop

Status: pending

Depends on: M5-T02

Scope:

- reject plan with comments;
- create PlanRevision;
- update constraints/missing inputs;
- preserve old plan versions.

Acceptance criteria:

- rejected plan does not execute;
- revised plan can be reviewed again.

### M5-T05. Implement graph DTOs for frontend

Status: pending

Depends on: M5-T03

Scope:

- scenario graph DTO;
- plan graph DTO;
- run graph skeleton DTO;
- node statuses;
- edges/dependencies;
- readiness and artifact placeholders.

Acceptance criteria:

- frontend can render graph without raw DB shape;
- scenario, plan and run graph are distinguishable.

### M5-T06. Implement plan and execution approval services

Status: pending

Depends on: M5-T03, M5-T04

Scope:

- approve/reject plan;
- approve/reject PlanTask;
- execution approval for ready automated nodes;
- batch approve for demo;
- events.

Acceptance criteria:

- execution is allowed only for approved plan and approved nodes;
- rejected node blocks dependent nodes.

## M6. DAG Runner, Research, Artifacts And Trace

### M6-T01. Create ScenarioRun from approved plan

Status: pending

Depends on: M5-T06

Scope:

- create run;
- run nodes from PlanTasks;
- initial statuses;
- event `execution.started`.

Acceptance criteria:

- run is linked to approved plan;
- run does not exceed approved plan.

### M6-T02. Execute approved automated DAG nodes

Status: pending

Depends on: M6-T01, M3-T03

Scope:

- execute approved automated nodes;
- parallelize independent ready nodes where safe;
- skip manual nodes;
- blocked/failure handling;
- node events.

Acceptance criteria:

- manual nodes do not execute automatically;
- failed node is visible in run graph.

### M6-T03. Implement competitor/trend research node

Status: pending

Depends on: M6-T02

Scope:

- research run;
- source references;
- summary;
- assumptions;
- confidence;
- freshness note;
- degraded mode.

Acceptance criteria:

- content/GTM artifact is not based only on seed data;
- degraded mode is visible to user;
- artifact receives missing-source/confidence metadata instead of hiding
  degraded research.

### M6-T04. Collect GTM artifact package

Status: pending

Depends on: M6-T03

Scope:

- markdown body or structured payload;
- GTM strategy brief;
- content plan;
- email sequence;
- measurement plan;
- automation map with candidate-node blueprint summaries;
- artifact metadata and source references.

Acceptance criteria:

- artifact is saved;
- artifact can be opened by task/run;
- artifact includes research confidence and automation blueprint summaries when
  available.

### M6-T05. Implement artifact review and full trace

Status: pending

Depends on: M6-T04

Scope:

- review form endpoint;
- rating/comment;
- request revision marker;
- task events;
- node execution events;
- artifact/review events.

Acceptance criteria:

- review is saved;
- event log shows all key demo actions.

## M7. Automation Discovery, Impact And Scenario Learning

### M7-T01. Detect manual/non-automated nodes

Status: pending

Depends on: M5-T03

Scope:

- manual marker;
- blocked due to missing integration;
- candidate for automation;
- reason field.

Acceptance criteria:

- plan/run graph shows where a human is needed;
- manual/blocked reason is stored.

### M7-T02. Implement automation suggestion model

Status: pending

Depends on: M7-T01

Scope:

- suggestion type;
- API/tool/MCP/n8n/manual fallback options;
- required inputs, credentials/tools and implementation steps;
- risk/approval note;
- linked run node.

Acceptance criteria:

- suggestion is saved as recommendation;
- suggestion is actionable enough to become a future n8n/MCP/API/document
  implementation task;
- suggestion does not change execution policy automatically.

### M7-T03. Implement automation discovery endpoint

Status: pending

Depends on: M7-T02

Scope:

- user-triggered discovery;
- recommendation output with actionable automation blueprints;
- event log;
- status `automation_candidate`.

Acceptance criteria:

- at least one demo node gets automation suggestion;
- suggestion explains why the node is not automated now and what would unblock
  it;
- production tools are not connected.

### M7-T04. Implement impact summary for MVP

Status: pending

Depends on: M6-T05

Scope:

- expected/proxy metrics;
- estimated time saved;
- estimated cost saved;
- confidence/assumptions;
- link to artifact and automation map.

Acceptance criteria:

- user sees measurable expected impact;
- metrics are clearly marked as estimates/proxy.

### M7-T05. Save successful run as ScenarioCandidate

Status: pending

Depends on: M6-T05, M7-T04

Scope:

- candidate scenario creation;
- link to source run/artifact/review;
- quality threshold;
- event `scenario.candidate_created`.

Acceptance criteria:

- useful run can be proposed for reuse;
- candidate is not treated as approved ScenarioVersion until review.

## M8. Frontend Control Plane

### M8-T01. Initialize frontend app

Status: pending

Depends on: M1-T04

Scope:

- Vite;
- React;
- TypeScript;
- Tailwind;
- shadcn/ui;
- routing.

Acceptance criteria:

- app starts locally;
- quality checks are configured.

### M8-T02. Create workspace-first layout

Status: pending

Depends on: M8-T01

Scope:

- workspace shell with left sidebar, breadcrumb/top context bar, main content
  region, right inspector panel and responsive view tabs;
- reusable visual control-plane component patterns for sidebar navigation,
  breadcrumbs, inspector, page tabs, entity rows, status badges, artifact viewer,
  timeline, review/comments, graph node cards and empty/skeleton states;
- sections: Workspace, Tasks, Scenarios, Approvals, Artifacts, Automation,
  Impact, Event Log, Settings;
- responsive shell.

Acceptance criteria:

- first screen is not a landing page;
- UI composition can reuse existing visual patterns without owning backend
  lifecycle semantics;
- UI receives MVP state through AI Office OS DTO/view-model adapters;
- nav matches MVP sections.

### M8-T03. Implement session bootstrap and prompt-first task intake

Status: pending

Depends on: M2-T06, M5-T01, M8-T02

Scope:

- create/read session;
- persist session id safely;
- quota state;
- prompt input;
- structured task card;
- missing input prompts.

Acceptance criteria:

- user gets isolated session;
- user creates task from free-form request;
- frontend does not contain LLM key.

### M8-T04. Implement task detail and scenario match UI

Status: pending

Depends on: M8-T03

Scope:

- task header/status;
- original request;
- structured task;
- scenario match list;
- exact/partial/no-match explanation;
- selected/composed scenario.

Acceptance criteria:

- after creating task user sees detail;
- scenario match result is understandable.

### M8-T05. Implement scenario/plan/run graph views

Status: pending

Depends on: M5-T05, M8-T04

Scope:

- Scenario, Plan and Run graph tabs;
- custom DAG renderer with pan/zoom/fit controls;
- graph/view DTO adapter boundary;
- node cards with colors/statuses;
- dependency edges;
- manual/approval/blocked/automation markers.

Acceptance criteria:

- graph is understandable without raw JSON;
- graph renders from `GraphViewDTO`, not UI-local domain assumptions;
- backend Scenario/Plan/Run/Node lifecycle remains source of truth;
- manual and approval nodes are visually distinct.

### M8-T06. Implement readiness and approval UI

Status: pending

Depends on: M5-T06, M8-T05

Scope:

- readiness matrix;
- approval queue/list;
- approval detail/card pattern;
- approve/reject plan;
- request plan revision;
- approve/reject nodes;
- batch approve for demo;
- comments and refresh status.

Acceptance criteria:

- user controls execution through UI;
- approval UI reflects AI Office OS plan/node/artifact approval semantics;
- decisions appear in event log.

### M8-T07. Implement artifact, review and automation map UI

Status: pending

Depends on: M6-T05, M7-T03, M8-T06

Scope:

- artifact viewer with markdown, tables, code blocks and optional Mermaid
  support when stable;
- review form and review/decision timeline;
- request revision/comment;
- automation opportunity map built from `AutomationSuggestion`.

Acceptance criteria:

- artifact is readable;
- review is saved;
- artifact/review/automation-map UI reuses visual control-plane patterns where
  useful;
- automation map is fed by AI Office OS automation suggestion DTOs;
- automation suggestions are visible as recommendations.

### M8-T08. Implement event log and impact summary UI

Status: pending

Depends on: M7-T04, M8-T07

Scope:

- activity-style timeline/list with filters;
- event type;
- timestamp;
- short payload summary;
- expected/proxy metrics;
- assumptions/confidence.

Acceptance criteria:

- user sees task history;
- event log is fed by AI Office OS events, not frontend-only state;
- impact is visible but not overstated.

### M8-T09. Polish empty/loading/error/quota/degraded states

Status: pending

Depends on: M8-T08

Scope:

- empty states;
- page/list skeleton loading states;
- API error states;
- quota exceeded state;
- degraded research state;
- blocked/manual node states.

Acceptance criteria:

- demo does not look broken during expected errors;
- quota/degraded/manual states are understandable.

## M9. Deployed Demo, CI/CD And Workshop Polish

### M9-T01. Configure GitHub Actions checks

Status: pending

Depends on: M8-T01

Scope:

- backend checks;
- frontend checks;
- tests;
- lint/type commands.

Acceptance criteria:

- push runs checks;
- checks are documented.

### M9-T02. Configure backend deploy

Status: pending

Depends on: M6-T05

Scope:

- hosted FastAPI;
- env vars;
- health endpoint;
- logs.

Acceptance criteria:

- deployed backend health is available;
- secrets are stored in deploy provider.

### M9-T03. Configure frontend deploy

Status: pending

Depends on: M8-T09

Scope:

- Vercel or equivalent;
- API URL config;
- build command;
- public URL.

Acceptance criteria:

- frontend opens publicly;
- LLM key does not appear in bundle.

### M9-T04. Configure Supabase deployed env

Status: pending

Depends on: M2-T06, M9-T02

Scope:

- Supabase project;
- schema apply;
- service role secret;
- anon key boundary;
- seed.

Acceptance criteria:

- deployed demo stores data by session/workspace;
- secret keys are not committed.

### M9-T05. Add deployed smoke checks

Status: pending

Depends on: M9-T02, M9-T03, M9-T04

Scope:

- health;
- create session;
- create task;
- match scenario;
- generate plan;
- assess readiness;
- approve;
- run;
- artifact exists.

Acceptance criteria:

- basic deployed flow is checked before demo.

### M9-T06. Prepare walkthrough script

Status: pending

Depends on: M9-T05

Scope:

- 5-7 minute script;
- demo request;
- expected screens;
- fallback plan;
- known limitations;
- OS-value proof checklist.

Acceptance criteria:

- demo can be shown without internal implementation details;
- research/tool risks are described;
- walkthrough explicitly proves graph, approvals, readiness, sources,
  automation map and scenario reuse instead of only showing generated content.

### M9-T07. Final public release safety review

Status: pending

Depends on: M9-T06

Scope:

- public docs scan;
- secrets scan;
- external-reference wording scan;
- confirm internal-only materials are not referenced from public docs.

Acceptance criteria:

- public MVP can be shared safely;
- workshop MVP scope is clear.
