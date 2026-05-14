#!/usr/bin/env bash
set -euo pipefail

TASKS_FILE="${RALPH_TASKS_FILE:-tasks.json}"
PROGRESS_FILE="${RALPH_PROGRESS_FILE:-progress.txt}"
MAX_ITERATIONS="${RALPH_MAX_ITERATIONS:-0}"

resolve_python() {
    if command -v python >/dev/null 2>&1; then
        echo "python"
        return 0
    fi

    if command -v python3 >/dev/null 2>&1; then
        echo "python3"
        return 0
    fi

    return 1
}

resolve_json_runtime() {
    local python_bin

    if python_bin="$(resolve_python)"; then
        echo "python:$python_bin"
        return 0
    fi

    if command -v node >/dev/null 2>&1; then
        echo "node:node"
        return 0
    fi

    return 1
}

resolve_agent() {
    if [[ -n "${RALPH_AGENT:-}" ]]; then
        echo "$RALPH_AGENT"
        return 0
    fi

    if command -v codex >/dev/null 2>&1; then
        echo "codex"
        return 0
    fi

    if command -v claude >/dev/null 2>&1; then
        echo "claude"
        return 0
    fi

    return 1
}

count_tasks_by_status() {
    local status="$1"
    local runtime
    local runtime_kind
    local runtime_bin

    runtime="$(resolve_json_runtime)" || {
        echo "Missing python/python3 or node, required for JSON parsing." >&2
        exit 1
    }

    runtime_kind="${runtime%%:*}"
    runtime_bin="${runtime#*:}"

    if [[ "$runtime_kind" == "python" ]]; then
        "$runtime_bin" - "$TASKS_FILE" "$status" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
status = sys.argv[2]

try:
    data = json.loads(path.read_text(encoding="utf-8"))
except FileNotFoundError:
    print(0)
    raise SystemExit(0)

if isinstance(data, dict):
    tasks = data.get("tasks", [])
elif isinstance(data, list):
    tasks = data
else:
    tasks = []

print(sum(1 for task in tasks if task.get("status") == status))
PY
        return 0
    fi

    "$runtime_bin" - "$TASKS_FILE" "$status" <<'JS'
const fs = require("fs");

const path = process.argv[2];
const status = process.argv[3];

let data;
try {
  data = JSON.parse(fs.readFileSync(path, "utf8"));
} catch (error) {
  if (error.code === "ENOENT") {
    console.log(0);
    process.exit(0);
  }
  throw error;
}

const tasks = Array.isArray(data) ? data : Array.isArray(data.tasks) ? data.tasks : [];
console.log(tasks.filter((task) => task && task.status === status).length);
JS
}

has_pending_tasks() {
    [[ "$(count_tasks_by_status pending)" -gt 0 ]]
}

validate_inputs() {
    local runtime
    local runtime_kind
    local runtime_bin

    runtime="$(resolve_json_runtime)" || {
        echo "Missing python/python3 or node, required for JSON parsing." >&2
        exit 1
    }

    runtime_kind="${runtime%%:*}"
    runtime_bin="${runtime#*:}"

    if [[ ! -f "$TASKS_FILE" ]]; then
        echo "Missing $TASKS_FILE. Create it from tasks.example.json after PRD/task preparation." >&2
        exit 1
    fi

    if [[ "$runtime_kind" == "python" ]]; then
        "$runtime_bin" - "$TASKS_FILE" <<'PY'
import json
import sys
from pathlib import Path

path = Path(sys.argv[1])
data = json.loads(path.read_text(encoding="utf-8"))

if isinstance(data, dict):
    tasks = data.get("tasks")
elif isinstance(data, list):
    tasks = data
else:
    tasks = None

if not isinstance(tasks, list):
    raise SystemExit("tasks.json must be either a task array or an object with a 'tasks' array")

for index, task in enumerate(tasks, start=1):
    if not isinstance(task, dict):
        raise SystemExit(f"Task #{index} must be an object")
    for field in ("id", "description", "status"):
        if field not in task:
            raise SystemExit(f"Task #{index} is missing required field: {field}")
PY
    else
        "$runtime_bin" - "$TASKS_FILE" <<'JS'
const fs = require("fs");

const path = process.argv[2];
const data = JSON.parse(fs.readFileSync(path, "utf8"));
const tasks = Array.isArray(data) ? data : data && Array.isArray(data.tasks) ? data.tasks : null;

if (!Array.isArray(tasks)) {
  throw new Error("tasks.json must be either a task array or an object with a 'tasks' array");
}

tasks.forEach((task, index) => {
  if (!task || typeof task !== "object" || Array.isArray(task)) {
    throw new Error(`Task #${index + 1} must be an object`);
  }

  for (const field of ["id", "description", "status"]) {
    if (!(field in task)) {
      throw new Error(`Task #${index + 1} is missing required field: ${field}`);
    }
  }
});
JS
    fi

    if [[ ! -f "$PROGRESS_FILE" ]]; then
        {
            echo "# Progress Log"
            echo
            echo "Created by scripts/ralph.sh."
        } >"$PROGRESS_FILE"
    fi
}

run_agent() {
    local agent="$1"
    local prompt="$2"
    local output_file

    case "$agent" in
        codex)
            output_file="$(mktemp -t ralph_codex.XXXXXX)"
            codex exec \
                --full-auto \
                --color never \
                -C "$PWD" \
                --output-last-message "$output_file" \
                "$prompt" >/dev/null
            cat "$output_file"
            rm -f "$output_file"
            ;;
        claude)
            claude --permission-mode acceptEdits -p "$prompt"
            ;;
        *)
            echo "Unsupported agent: $agent" >&2
            return 1
            ;;
    esac
}

notify_done() {
    local message="$1"

    if command -v say >/dev/null 2>&1; then
        say "$message"
    fi
}

build_prompt() {
    local private_files=""
    local private_file

    if [[ -d "docs_ru" ]]; then
        while IFS= read -r private_file; do
            private_files+="- @$private_file"$'\n'
        done < <(
            find docs_ru -maxdepth 1 -type f \
                \( -name "README.md" \
                -o -name "prd-full.md" \
                -o -name "roadmap-private.md" \
                -o -name "tasks-private.md" \
                -o -name "public-private-boundary.md" \
                -o -name "*ui-audit*.md" \) \
                | sort
        )
    fi

    cat <<EOF
You are working in the AI Office OS repository.

Files to use:
- @$TASKS_FILE
- @$PROGRESS_FILE
- @AGENTS.md
- @docs/product.md
- @docs/architecture.md
- @docs/roadmap.md
- @docs/kanban.md
- @docs/setup.md
- @docs/implementation-loop.md
${private_files:+
Private/local implementation notes to use when present:
$private_files}

If these files exist, read them before architectural changes:
- @docs/product.md
- @docs/architecture.md
- @docs/kanban.md
${private_files:+
If private/local implementation notes are listed above, read them too and use
them as the higher-specificity implementation guide when they do not conflict
with public MVP scope. Keep private details out of public docs and commits.}

Pick exactly one task:
1. Choose one task with status "pending".
2. Prefer higher priority, but only choose a task whose dependencies are already "done".
3. If no dependency-ready task exists, write the blocker to $PROGRESS_FILE and stop.

Work rules:
1. Implement only the chosen task.
2. Keep the change small, typed, and consistent with the existing project.
3. Do not use mock data where a real schema or integration is required.
4. Do not commit secrets or edit .env files.
5. Update only the chosen task metadata in $TASKS_FILE.
6. Add a concise iteration entry to $PROGRESS_FILE with what changed, checks run, and next notes.
7. Run the task's own test_steps when practical.
8. Run focused quality checks. For this repo, prefer:
   - uv run ruff check .
   - uv run mypy backend
   - uv run pytest
9. Mark the chosen task as "done" only after the relevant checks pass or clearly document any blocked check.
10. Create one git commit for the completed task.

Return <promise>COMPLETE</promise> only when the chosen task is implemented, task/progress files are updated, checks were handled, and the commit was created.
EOF
}

main() {
    validate_inputs

    local iteration=1
    local agent
    local prompt
    local result
    local pending
    local done_count

    agent="$(resolve_agent)" || {
        echo "No supported agent found. Install codex or claude, or set RALPH_AGENT." >&2
        exit 1
    }

    while has_pending_tasks; do
        if [[ "$MAX_ITERATIONS" -gt 0 && "$iteration" -gt "$MAX_ITERATIONS" ]]; then
            echo "Reached RALPH_MAX_ITERATIONS=$MAX_ITERATIONS. Stopping."
            exit 0
        fi

        pending="$(count_tasks_by_status pending)"
        done_count="$(count_tasks_by_status done)"

        echo "Iteration $iteration"
        echo "Agent: $agent"
        echo "Tasks pending: $pending, done: $done_count"
        echo "-----------------------------------"

        prompt="$(build_prompt)"
        result="$(run_agent "$agent" "$prompt")"

        echo "$result"

        if [[ "$result" == *"<promise>COMPLETE</promise>"* ]]; then
            echo "Task completed."
            pending="$(count_tasks_by_status pending)"
            if [[ "$pending" -eq 0 ]]; then
                echo "All tasks completed."
                notify_done "All tasks completed."
                exit 0
            fi
            echo "Remaining tasks: $pending. Continuing..."
            notify_done "Task completed. Continuing."
        else
            echo "Agent did not return completion promise. Stopping to avoid spinning."
            exit 1
        fi

        ((iteration++))
    done

    echo "All tasks completed. Iterations: $((iteration - 1))"
    notify_done "All tasks completed."
}

main "$@"
