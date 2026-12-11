# Contributing to dockchain

Thanks for helping! Bug reports, docs fixes, new examples and code are all welcome. This page gets you from zero to an open pull request.

## Before you start

- **Small fix?** Open a PR straight away.
- **Bigger change** (a new command, a new pipeline key, anything over a day)? Open an issue first so we can agree on the shape, then plan it with OpenSpec (see below).
- **Security problem?** Don't open an issue. Follow [SECURITY.md](SECURITY.md).

Read [CLAUDE.md](CLAUDE.md) once. It's short, it's the house style for people and AI agents alike, and reviews check against it.

## Set up

### Option 1: devcontainer (recommended)

You need [Docker](https://www.docker.com/) and [VS Code](https://code.visualstudio.com/) with the Dev Containers extension. For the prompt's icons, install the [MesloLGS NF](https://github.com/romkatv/powerlevel10k#fonts) font.

1. Fork the repo on GitHub, then clone your fork and open it: `code dockchain`
2. Run **Dev Containers: Reopen in Container**.

You get Python 3.12 with dockchain installed in editable mode, pytest and ruff, the pre-commit hooks, gitleaks and Trivy, the Docker CLI, OpenSpec, and `gh` with the `gh stack` extension. Run `make` to see the shortcuts.

### Option 2: your own machine

Python 3.10 or newer, then:

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -e ".[dev]" pre-commit
pre-commit install
```

## Make a change

1. Create a branch named `<type>/<short-description>`, e.g. `fix/timeout-on-windows` (types are listed in CLAUDE.md).
2. Write the code and a test for it. Tests run offline with `make test`.
3. Run the checks CI will run:

   ```bash
   make lint    # ruff, gitleaks, YAML/JSON checks, workflow lint
   make test
   make scan    # gitleaks over history + Trivy (devcontainer has both)
   ```

4. Commit with a message that says what changed and why, in plain words: `Stop retries after a task times out`.

### Planning with OpenSpec

Bigger features start as a spec in [`openspec/`](openspec/), using [OpenSpec](https://github.com/Fission-AI/OpenSpec). The CLI is in the devcontainer, and Claude Code picks up its skills from `.claude/skills/`:

```text
/openspec-propose add http-step     # writes proposal, design and tasks for review
/openspec-apply-change              # builds it, task by task
/openspec-archive-change            # folds the result into openspec/specs/
```

Outside the devcontainer, install it with `npm i -g @fission-ai/openspec` and turn off its usage stats once with `openspec config set telemetry.enabled false`.

On Windows, `.claude/skills/openspec*` are symlinks. Clone with symlinks on (`git config --global core.symlinks true`, plus Windows Developer Mode), or run `openspec update` after cloning to repair them.

## Open a pull request

- Fill in the [PR template](.github/pull_request_template.md): a one or two sentence summary, one line per changed file, and how you tested it.
- Keep it to about **500 lines** of hand-written change. Bigger work goes up as a stack of small PRs with [`gh stack`](https://github.com/github/gh-stack):

  ```bash
  gh auth login                          # once
  gh stack init feat/pipeline-config     # first layer
  # ...commit...
  gh stack add feat/run-engine           # next layer, built on the first
  # ...commit...
  gh stack submit --auto                 # opens one PR per layer
  gh stack sync                          # after review changes
  ```

- CI must show a green **CI passed** check. PRs from forks run with read-only access and no secrets, so nothing you push can leak anything.
- A code owner reviews every PR. Reviews look at correctness, security, readability, docs, tests and size, in that order.

## Code of conduct

Be kind, assume good intent, and keep feedback about the code. Harassment of any kind gets you removed from the project.
