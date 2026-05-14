# AI Office OS: product and workshop MVP

Статус: публичная спецификация workshop MVP v2

AI Office OS - open-source demo project, который показывает, как собрать
управляемый AI workflow для бизнес-задач. Продукт находится не вокруг чата, а
вокруг business task, scenario memory, прозрачного плана, approval gates,
исполнения через ноды, проверяемых артефактов и поиска автоматизаций.

Главная идея demo:

```text
business request
-> structured business task
-> similar scenario search
-> plan DAG + automation readiness
-> approvals
-> execution
-> artifact + automation map
-> review
-> validated scenario candidate
```

Проект не строит autonomous AI company и не является чат-ботом. Центр продукта -
business task, найденный или сгенерированный план, поузловой контроль,
исполнение только разрешенных automated steps, event log и понятная карта того,
что можно автоматизировать дальше.

## 1. Проблема

Многие AI-продукты начинаются с чата. Это удобно для экспериментов, но плохо
подходит для повторяемой бизнес-работы:

- результат сложно контролировать;
- непонятно, какой план выполняется;
- не видно, где нужен approval;
- трудно объяснить, что именно сделал AI;
- сложно отделить automated work от manual work;
- не видно, какие части задачи можно превратить в автоматизацию;
- успешные решения не превращаются в переиспользуемые сценарии;
- трудно сравнить и ревьюить результат.

AI Office OS demo решает это через управляемую business task, поиск похожих
validated scenarios, генерацию plan DAG, readiness assessment, PlanTask nodes,
approval, execution, artifact, automation suggestions, review и event log.

## 2. Для кого проект

Публичный workshop MVP рассчитан на:

- участников DataFest/ODS мастер-класса;
- DS и ML/AI engineers, изучающих agentic workflow;
- разработчиков, которым нужен пример controlled AI workflow;
- продуктов;
- solo founders и менеджеров, которым нужен понятный AI-assisted подход к
  бизнес-задачам;
- людей, которые хотят понять, чем AI workflow control plane отличается от
  одиночного LLM/agent tool.

## 3. Основные понятия

`BusinessTask` - структурированная бизнес-задача. Пользователь вводит задачу
обычным языком, а система превращает ее в цель, контекст, expected artifact,
ограничения, доступные tools, критерии успеха и требуемые approvals.

`Scenario` - validated reusable workflow для повторяемого класса задач.
Scenario появляется из уже исполненного и подтвержденного plan/run или из
reviewed scenario draft. Он хранит graph, inputs, outputs, required
capabilities, approval gates, quality criteria и историю успешности.

`ScenarioDraft` - черновик нового scenario, созданный Scenario Creation Engine.
Draft нельзя исполнять как validated scenario, пока человек его не review'нул и
не активировал.

`Plan` - конкретный DAG выполнения текущей BusinessTask. Plan может быть взят
из exact matched scenario, собран из похожих scenarios/fragments или создан с
нуля engine'ом.

`PlanTask` или `Node` - узел plan/run graph. Node описывает expected input,
expected output, dependencies, required capabilities, executor type, tools,
risk, autonomy status, approval status и execution status.

`Automation readiness` - классификация каждой node до запуска execution:
`autonomous_ready`, `needs_approval`, `needs_input`, `needs_tool_connection`,
`manual_only`, `blocked`, `automation_candidate`.

`Scenario graph` - reusable карта validated/draft scenario.

`Plan graph` - предложенный DAG под текущую business task до execution.

`Run graph` - фактическое исполнение approved plan со статусами, outputs,
blocked/manual nodes, automation suggestions и events.

`Artifact` - проверяемый результат: документ, таблица, план, checklist,
analysis, automation map или набор deliverables.

`Approval` - решение человека. В MVP approval нужен для plan и для запуска
PlanTask nodes.

## 4. Scope workshop MVP

В публичный MVP входит:

- deployed demo site;
- локальный запуск;
- isolated workspace/session без полноценной auth;
- demo company context;
- visual control plane UI с reusable patterns для workspace shell, sidebar,
  breadcrumbs, right inspector panel, view tabs, graph node cards, artifact
  viewer, review timeline, event log и automation opportunity map;
- prompt-first task intake с последующей структуризацией BusinessTask;
- scenario memory/retrieval для поиска похожих validated scenarios;
- Scenario Creation Engine, который может создать или адаптировать scenario
  draft;
- один убедительный end-to-end demo workflow: `gtm_launch`, где `content_plan`
  является ключевым модулем;
- `content_plan` как первый validated scenario/fragment;
- seed scenario library с малым числом quality scenarios и понятной логикой
  будущего расширения в разные бизнес-домены;
- plan generation как DAG;
- automation readiness assessment до execution, где rules-first checks являются
  обязательными, а LLM может только дополнять reasoning/explanation;
- PlanTask nodes с dependencies, expected outputs, required capabilities и
  markers;
- separate plan approval and execution approval;
- per-node approval/edit/skip/manual controls;
- execution только approved automated nodes;
- parallel execution для независимых ready nodes;
- visible competitor/trend research node с sources, assumptions, confidence и
  degraded mode;
- подсветка manual/non-automated/blocked nodes;
- automation discovery как recommendation: какие tools, MCP, n8n workflow,
  API или документы нужны для автоматизации node;
- actionable automation blueprints для candidate nodes: draft n8n/MCP/API plan,
  required credentials, risks, approval policy и manual fallback;
- artifact generation;
- artifact review и request revision;
- event log;
- impact summary с expected/proxy metrics, assumptions и confidence;
- successful run -> candidate scenario для будущего reuse;
- server-side LLM key;
- per-session limits;
- CI/CD и smoke checks для demo.

Первый сильный e2e demo - `gtm_launch`: подготовка go-to-market запуска для
B2B сервиса. Он включает market/competitor research, content plan, email
sequence, publication checklist, measurement plan и automation opportunity map.

## 5. Основной demo-flow

Пример пользовательского запроса:

> Мы запускаем новый B2B сервис для малого бизнеса. Нужно подготовить
> go-to-market запуск на две недели: исследовать конкурентов, собрать
> контент-план для Telegram, набросать email sequence, показать ручные шаги и
> предложить автоматизации.

Flow:

1. Пользователь открывает demo и получает isolated session.
2. Пользователь видит demo company context.
3. Пользователь вводит бизнес-задачу обычным языком.
4. Система нормализует task: цель, контекст, outputs, ограничения, tools,
   критерии успеха, missing inputs.
5. Система ищет похожие validated scenarios.
6. Если есть exact match, система предлагает scenario.
7. Если есть partial match, система собирает plan из scenario fragments.
8. Если match нет, Scenario Creation Engine создает новый draft/plan.
9. Система строит plan DAG и показывает PlanTask nodes.
10. Для каждой node система показывает readiness: что может выполнить сама, где
    нужен approval, где нужны документы, где нужна integration, что остается
    manual/blocker.
11. Пользователь review'ит план, вносит уточнения или отправляет plan на
    revision.
12. После plan approval пользователь отдельно approves execution для ready
    automated nodes или отдельных PlanTask nodes.
13. Система выполняет только approved automated nodes, параллелит независимые
    ready nodes и не трогает manual/blocked nodes.
14. Research node выполняется как отдельный visible шаг: собирает sources,
    summary, assumptions и confidence. Если web/research tool недоступен,
    node переходит в degraded mode: artifact явно помечает missing sources,
    снижает confidence и не притворяется полноценным external research.
15. Manual/blocked nodes остаются видимыми с причиной и automation suggestion.
16. Система создает artifact package.
17. Пользователь review'ит artifact, может принять результат или запросить
    revision.
18. Система показывает event log и impact summary.
19. Если run полезный, система сохраняет его как candidate scenario для
    будущего reuse.

## 6. Как создается BusinessTask

MVP использует prompt-first intake:

1. Пользователь пишет задачу в свободной форме.
2. Backend вызывает LLM structured extraction.
3. Система показывает structured task card:
   - цель;
   - expected artifact;
   - аудитория/сегмент;
   - каналы;
   - сроки;
   - доступные данные;
   - доступные tools/integrations;
   - ограничения;
   - критерии успеха;
   - required approvals.
4. Если не хватает критичных вводных, система задает короткие уточнения.
5. После подтверждения создается BusinessTask и начинается scenario search.

## 7. Как выглядит граф

Граф является рабочей картой исполнения, а не декоративной схемой.

Каждая node содержит:

- title;
- node type: research, reasoning, generation, code_agent, integration, manual,
  approval, review;
- expected input;
- expected output;
- dependencies;
- required capabilities;
- suggested executor;
- tools allowed;
- risk level;
- readiness status;
- approval status;
- execution status;
- cost/time estimate;
- evidence/sources;
- linked output/artifact.

Минимальный `gtm_launch` graph:

```text
Task intake
-> Context check
-> Scenario search
-> Market and competitor research
-> Audience pain analysis
-> GTM strategy framing
-> Content plan
-> Email sequence
-> Publication checklist
-> Measurement plan
-> Automation opportunity map
-> Artifact review
-> Candidate scenario save
```

UI должен быть тонким визуальным слоем над backend DTOs. Source of truth для
`Scenario`, `Plan`, `Run`, `Node`, `Artifact`, `Approval`, `Event` и
`AutomationSuggestion` находится в backend domain model. Frontend может
переиспользовать существующие visual control-plane patterns/components, но не
должен определять lifecycle, statuses или approval semantics.

## 8. Исполнители nodes

Node не привязана жестко к одному AI provider. Она описывает работу и required
capabilities. Исполнитель подбирается через executor registry.

В MVP допустимые executor classes:

- `llm_structured` - structured LLM call;
- `research_adapter` - web/search/research с degraded mode;
- `agent_worker` - Codex/Claude/OpenClaw-like worker через adapter boundary;
- `integration_adapter` - только safe/demo actions в MVP;
- `human` - ручной шаг;
- `approval_gate` - human approval;
- `artifact_builder` - сборка финального результата.

Под капотом MVP может использовать современные agentic workflow primitives:
graph runtime, tool adapters, tracing, human-in-the-loop и skill-like capability
packages. Это не маркетинговое обещание и не "агенты ради агентов": Scenario
остается бизнес-workflow, Plan остается текущим DAG, а skill/capability package
является переиспользуемым способом исполнить отдельный тип node.

Production external actions в MVP не выполняются. Они могут появляться только
как automation suggestions.

## 9. `gtm_launch` artifact package

Итоговый artifact для основного demo должен содержать:

- GTM strategy brief;
- competitor/trend summary;
- audience pains and positioning assumptions;
- content pillars;
- контент-календарь на период;
- channel per item;
- goal per item;
- post briefs или draft headlines;
- email sequence draft;
- publication checklist;
- measurement plan;
- manual/blocked steps;
- automation opportunity map;
- suggested n8n/MCP/API workflow ideas;
- automation blueprint per candidate node: required inputs, credentials/tools,
  approval/risk notes and manual fallback;
- assumptions, risks, confidence;
- review recommendations.

## 10. Что не входит в public MVP

В первый публичный MVP не входит:

- production-ready SaaS;
- billing;
- полноценный RBAC;
- scenario marketplace;
- production publishing в соцсети;
- реальные рекламные траты;
- автономные внешние действия;
- подключение всех CRM и каналов;
- production operations.

## 11. Как MVP доказывает ценность

MVP должен выигрывать не тем, что "AI написал контент-план", а тем, что он:

- находит похожие validated workflows;
- строит подробный DAG даже для большой бизнес-задачи;
- заранее показывает, что automated, manual, blocked или needs input;
- позволяет approve/edit nodes до запуска;
- исполняет только разрешенное;
- сохраняет sources, assumptions, outputs и events;
- показывает automation opportunities поверх реального плана;
- превращает успешный run в candidate scenario.

Главная product proof для `gtm_launch`: пользователь должен увидеть не один
сгенерированный документ, а управляемую систему работы. Demo обязано показать
graph, approvals, readiness, sources, automation map и scenario reuse в одном
коротком flow. Если эти элементы не видны, `gtm_launch` превращается в дорогую
оболочку вокруг prompt-to-document и не доказывает OS-value.

В начале scenario memory может содержать мало сценариев. Это приемлемо для
MVP, если сценарии качественные, объясняют matching/composition и показывают
путь к расширению библиотеки в разные бизнес-домены. Ценность MVP не в размере
библиотеки, а в доказательстве механики: validated workflow -> plan -> run ->
review -> reusable candidate.

Это отличает AI Office OS от одиночного Claude/Codex/MCP session: система
создает reusable operational memory, workflow graph, approval layer и
automation discovery.

## 12. Критерии успеха MVP

MVP считается готовым для демонстрации, если участник может:

1. Открыть deployed demo.
2. Получить isolated workspace/session.
3. Создать business task через prompt-first intake.
4. Увидеть structured task card и missing inputs.
5. Получить найденный, собранный или сгенерированный scenario/plan.
6. Увидеть scenario graph, plan graph и run graph.
7. Понять, чем Scenario отличается от Plan и Run.
8. Увидеть automation readiness по каждой node.
   Readiness должен опираться на явные checks: inputs, tools, risk, approval,
   executor availability и output verifiability.
9. Отправить rejected plan на revision.
10. Утвердить plan.
11. Утвердить запуск отдельных automated nodes.
12. Запустить execution только approved automated nodes.
13. Увидеть manual/blocked/non-automated nodes.
14. Увидеть research output или degraded mode.
15. Получить GTM/content artifact package.
16. Увидеть automation opportunity map.
    Минимум одна candidate node должна иметь actionable automation blueprint,
    а не только общую рекомендацию.
17. Оставить review или запросить revision.
18. Увидеть event log.
19. Увидеть impact summary с proxy metrics, assumptions и confidence.
20. Сохранить успешный run как candidate scenario.
