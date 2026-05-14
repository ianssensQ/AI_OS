# Implementation Loop

This project can use an iterative agent loop after PRD and task preparation.

## Files

- `tasks.json` is the active implementation queue.
- `progress.txt` is the handoff log between iterations.
- `scripts/ralph.sh` runs one task per iteration through `codex` or `claude`.

Use `tasks.example.json` and `progress.example.txt` as starting templates. Do not
copy task lists from another product into this repository.

## Task Selection

Each iteration asks the agent to:

1. Read `tasks.json`, `progress.txt`, `AGENTS.md`, and project docs.
2. Pick exactly one `pending` task whose dependencies are `done`.
3. Prefer the highest priority dependency-ready task.
4. Implement only that task.
5. Run relevant checks.
6. Update only that task's metadata.
7. Append a progress entry.
8. Create one git commit.

The loop continues only when the agent returns `<promise>COMPLETE</promise>`.
If the agent does not return that marker, the script stops to avoid repeating a
broken or blocked iteration.

## Usage

From WSL, Git Bash, Linux, or macOS:

```bash
cp tasks.example.json tasks.json
cp progress.example.txt progress.txt
bash scripts/ralph.sh
```

On Windows, if Git Bash is installed but `bash` is not on PATH:

```powershell
& "C:\Program Files\Git\bin\bash.exe" scripts/ralph.sh
```

For a safe first run from PowerShell, limit Ralph to one iteration:

```powershell
$env:RALPH_MAX_ITERATIONS = "1"
& "C:\Program Files\Git\bin\bash.exe" scripts/ralph.sh
```

If `uv` or `python` were installed in the same PowerShell session, either open a
fresh PowerShell first or refresh Git Bash's PATH for this run:

```powershell
$env:RALPH_MAX_ITERATIONS = "1"
& "C:\Program Files\Git\bin\bash.exe" -lc 'export PATH="$HOME/.local/bin:$PATH"; scripts/ralph.sh'
```

Useful options:

```bash
RALPH_AGENT=codex bash scripts/ralph.sh
RALPH_AGENT=claude bash scripts/ralph.sh
RALPH_MAX_ITERATIONS=1 bash scripts/ralph.sh
RALPH_TASKS_FILE=docs/tasks.json RALPH_PROGRESS_FILE=docs/progress.txt bash scripts/ralph.sh
```

## Notes

- Keep `tasks.json` generated from the AI Office OS PRD, not from examples.
- Keep tasks small enough for one focused commit.
- Put secrets only in `.env` files and never commit them.
- If a task requires a real external integration, document any unavailable
  credentials or service state instead of replacing it with fake behavior.
