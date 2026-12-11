# CLAUDE.md

Rules for anyone, human or AI, writing code in this repo. The README explains what the project is; this file explains how to work in it.

## The one rule

**A junior engineer should be able to read any file here, top to bottom, and understand it without opening five other files.** When a rule below conflicts with being clever, pick readable.

## Decisions already made

Follow these. Don't reopen them in a PR; raise them with the owner first.

- **What it is:** a small ETL orchestrator. Pipelines are YAML files; people run them with a few terminal commands. No web server, no message queue, no database server.
- **Runs on a Raspberry Pi:** slow is fine, heavy is not. Run history lives in SQLite and plain files. Default to one task at a time.
- **Python 3.10+.** Runtime dependencies are only PyYAML, click and rich. Anything else uses the standard library; a new dependency needs the owner's OK in the PR description.
- **Agents are users too:** every command that reports something gets `--json` and a meaningful exit code, and never needs a keyboard.
- **Mascot:** Barnaby the barnacle, an original character. Never base art, names or jokes on someone else's character.
- **License:** Apache-2.0. Don't copy code from projects with an incompatible license; note the source and license of anything vendored.
- **Still open** (ask, don't pick): plugin system for third-party steps, a web UI.

## Naming

Names say what the thing does or holds. If you need a comment to explain a name, rename it.

| Bad | Good | Why |
|---|---|---|
| `_scraper()` | `_scrape_excel_files()` | says what it scrapes |
| `handle(event)` | `mark_task_failed(event)` | says what happens |
| `RunManager` | `RunHistoryStore` | "Manager" says nothing |
| `cfg`, `p`, `res` | `pipeline_config`, `pipeline`, `task_result` | no abbreviations |
| `done = True` | `is_run_finished = True` | booleans read as yes/no questions |
| `TIMEOUT = 30` | `DEFAULT_TIMEOUT_SECONDS = 30` | constants carry their unit |

- Functions are verb phrases (`load_pipeline`, `run_task`). Classes are noun phrases (`Pipeline`, `TaskResult`).
- `snake_case` for functions and variables, `PascalCase` for classes, `UPPER_CASE` for constants. A leading `_` means "only used in this file".
- Common short forms are fine: `id`, `url`, `db`, `ctx` for the task context.
- Tests describe the behaviour: `test_failed_task_skips_everything_downstream`.

## Keep it shallow

- **No abstraction until there are two real uses today.** No base class with one subclass, no factory, no plugin registry written "for later".
- **No metaprogramming:** no metaclasses, no `__getattr__` tricks, no decorators that hide control flow. `@dataclass` and click's decorators are fine.
- **One job per function, about 30 lines max.** If you're writing "and" to describe it, split it.
- **Flat control flow:** return early instead of nesting; at most two levels of `if`/`for`.
- **Loops over clever one-liners.** A comprehension with one `for` and one `if` is fine; past that, write a loop.
- **Plain data:** use `@dataclass` for data with no behaviour.
- Type hints on every function signature. Group code by feature (`engine.py`, `cron.py`), not by type (`utils.py`, `helpers.py`).

## Docstrings

Every **public function, class and module** gets a docstring, in this shape:

```python
def load_pipeline(path: Path) -> Pipeline:
    """Read a pipeline YAML file and check it.

    Raises ConfigError listing every problem found, not just the first.
    """
```

- **First line:** one sentence, starts with a verb, says *what* it does, not *how*.
- **Optional note:** one or two sentences, only for something a caller must know (side effects, what it raises).
- Don't repeat the type hints in prose. Never longer than about 8 lines; if it needs more, the function does too much.
- **Private helpers:** no docstring unless the name can't carry it.

## Comments

The code says *what*. Comments say *why*, and only when the code can't.

Write a comment for:
- A number that was tuned or chosen: `# 4 redraws a second keeps the dashboard light on a Pi`
- A workaround, with a link to the issue.
- A one-off decision someone would otherwise "fix".

Don't write:
- Comments that repeat the code (`# increment count`).
- Commented-out code. Git remembers it.
- Banners inside functions, or changelog notes ("changed by X on Y").
- A `TODO` without a reason and an owner or issue link.

Config files and shell scripts follow the existing style: `# ----` section headers, `set -euo pipefail` in bash, emoji log lines in devcontainer scripts.

## Security

- **Never commit a secret.** Real values live in environment variables or a git-ignored `.env`; GitHub Actions secrets for CI. Example pipelines use placeholders only.
- **Pipelines run the user's own commands,** so `shell=True` for `run:` tasks is expected. Anything else that builds a command, SQL or path from data must not let that data change its meaning: pass lists to `subprocess`, use `?` placeholders in SQL, check names against an allow-list.
- **Secrets stay out of logs:** don't write environment values into task logs or `--json` output.
- **Checks that must pass:** pre-commit (`make lint`) runs ruff and gitleaks on every commit; the Security workflow runs gitleaks over full history and Trivy on every PR and weekly. Run `make scan` locally for the same scans.
- **Don't silence a scanner to get green.** A real false positive goes in `.trivyignore.yaml`, a `gitleaks:allow` comment or a `# noqa: <rule>` with a path and a one-line reason.
- **GitHub Actions:** pin every action to a commit SHA with the version in a comment, default `permissions: contents: read`, `persist-credentials: false`, and never use `pull_request_target`: PRs come from forks of a public repo. Prefer installing a checksum-verified binary over adding a third-party action. Scanner versions are bumped by hand in both `.github/workflows/security.yml` and `.devcontainer/Dockerfile`.

## Workflow

- Work on a branch and open a PR. Never push to `main`.
- **Branch names:** `<type>/<short-description>`, lowercase kebab-case, about 2 to 5 words. Types match the commit prefixes:

  | Type | For | Example |
  |---|---|---|
  | `feat/` | new behaviour | `feat/replay-from-task` |
  | `fix/` | a bug | `fix/timeout-on-windows` |
  | `chore/` | tooling, config, deps | `chore/bump-ruff` |
  | `docs/` | docs only | `docs/raspberry-pi-setup` |
  | `refactor/` | same behaviour, cleaner code | `refactor/split-task-runner` |
  | `test/` | tests only | `test/cron-edge-cases` |
  | `ci/` | GitHub Actions | `ci/arm-runner` |

- **Plan bigger work with OpenSpec** (anything over a day, or a new command or pipeline key): `/openspec-propose <idea>` writes a proposal, design and tasks under `openspec/changes/`, `/openspec-apply-change` builds it, `/openspec-archive-change` folds the result into `openspec/specs/`. Small fixes skip it.
- `make lint`, `make test` and `make scan` pass before you open the PR.
- **CI** (`.github/workflows/ci.yml`) runs lint, the tests on Linux, Windows, macOS and ARM, and the security scans on every PR push. Only merge when its `CI passed` check is green. A new check goes in as a job in `ci.yml` and in the `needs` list of `ci-passed`, never as a separate required check.
- Tests use pytest and run offline. New behaviour comes with a test; every bug fix comes with a test that failed before the fix.

## Stacked PRs

Split a big change into a stack of small PRs, each building on the one below, so every review shows only one layer's diff. We use GitHub's native stacks with the [`gh stack`](https://github.com/github/gh-stack) CLI extension, installed by the devcontainer (run `gh auth login` once). Its full guide is the `gh-stack` skill in `.claude/skills/` (vendored from gh-stack, MIT; bump it with the extension pin in `postCreate.sh`).

- **When:** a change over about 500 lines, or one with clear layers (config, then the engine, then the CLI). A small PR stays a single PR.
- **Order:** foundations at the bottom, code that uses them above, wiring and docs at the top. Each layer passes CI on its own.
- **Names:** each layer is a branch following the branch rules above, e.g. `feat/pipeline-config` <- `feat/run-engine`.
- **Commands:** `gh stack init <branch>`, commit, `gh stack add <next-branch>`, commit, `gh stack submit --auto`. After review changes, `gh stack sync`. Only the owner merges.
- **Without the extension,** open each PR with its base set to the branch below it and start the description with `Stack: 2 of 3, builds on #<number>`.

## Pull requests

Write every PR so the reviewer knows where to start. Follow `.github/pull_request_template.md`:

- **Open with a one or two sentence summary** of what the PR does and why.
- **Add GitHub callouts only when they help,** usually on a large or confusing diff: `> [!TIP]` which file to read first, `> [!IMPORTANT]` why the diff is this size and what is safe to skim.
- **Add a Mermaid diagram** when the change has more than one moving part. Skip it for small, single-file changes.
- **One line per changed file** in the Changes list: what and why.
- **Keep it around 500 lines** of hand-written change. Generated or vendored files don't count, but say which they are.
- **Concise:** if a section doesn't help the reviewer, delete it.

Reviews check, in this order: correctness, security, readability, docs, tests, scope (about 500 lines), and these rules.
