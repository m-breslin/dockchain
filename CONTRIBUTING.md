# Contributing to Dockchain

Thanks for your interest in Dockchain. Bug reports, ideas, documentation fixes and code are all welcome.

Dockchain is an ETL ledger designed first for AI agents. An agent should be able to inspect, transform and load data through Dockchain commands without reading the data into its own context, and every action should leave a verifiable record of what happened and why. Keep that goal in mind when you propose a change: agent-facing output should be compact and machine-readable, and ledger records must never be rewritten in place.

## Before you start

- **Small fixes** (typos, documentation, an obvious bug): open a pull request directly.
- **Anything larger** (a new operation, a CLI command, a change to how records are stored): open an issue first, or write an OpenSpec proposal (see [Planning changes with OpenSpec](#planning-changes-with-openspec)) so the design can be agreed before you write code.

## Setting up

### Option 1: Dev container (recommended)

Open the repository in VS Code and choose **Reopen in Container**, or open it in GitHub Codespaces. The container includes Python 3.12, uv, Docker CLI, GitHub CLI, Node.js and OpenSpec, and installs the project's dependencies and pre-commit hooks.

After the container starts, sign in to GitHub and add the stacked pull request extension:

```bash
gh auth login
gh extension install github/gh-stack
```

### Option 2: Local machine

You need:

- Python 3.12+
- [uv](https://docs.astral.sh/uv/)
- Optional: [GitHub CLI](https://cli.github.com/), Node.js 20.19+ for [OpenSpec](https://github.com/Fission-AI/OpenSpec), and Docker

Then:

```bash
git clone https://github.com/m-breslin/dockchain.git
cd dockchain
make install-deps
```

## Making a change

1. Create a branch from `main` with a short, descriptive name, such as `feat/sql-operation` or `fix/verify-empty-run`.
2. Make your change and add or update tests under `tests/`.
3. Run the same checks that CI runs:

   ```bash
   make pr-tests
   ```

   This runs the pre-commit hooks, Ruff linting and format checks, MyPy, and pytest. A pull request can't be merged until this passes in GitHub Actions.

4. Commit using a [Conventional Commits](https://www.conventionalcommits.org/) prefix, matching the existing history:

   | Prefix | Use for |
   |---|---|
   | `feat:` | New behaviour |
   | `fix:` | Bug fixes |
   | `docs:` | Documentation only |
   | `test:` | Tests only |
   | `refactor:` | Code changes that don't change behaviour |
   | `chore:` | Tooling, dependencies, CI |

5. Push your branch and open a pull request against `main`. Fill in the pull request template.

Useful individual commands:

| Command | Description |
|---|---|
| `make test` | Run tests |
| `make lint` | Run Ruff linting |
| `make format` | Fix formatting and auto-fixable lint issues |
| `make type-check` | Run MyPy |
| `make pr-tests` | Run every check required for a pull request |

## Stacked pull requests

Keep pull requests small. If a feature needs several steps (for example, a record-format change, then a new command that uses it, then documentation), split it into a stack of pull requests where each one builds on the one before.

Dockchain uses GitHub's [`gh stack`](https://github.com/github/gh-stack) extension for this:

```bash
gh stack sync      # fetch, rebase the stack, push and update pull requests
gh stack submit    # push every branch and create or update its pull request
gh stack rebase    # rebase each branch onto the one below it
```

Run `gh stack --help` for the full list of commands. Each pull request in a stack must pass `make pr-tests` on its own.

## Planning changes with OpenSpec

Larger changes are planned with [OpenSpec](https://github.com/Fission-AI/OpenSpec) so humans and AI assistants agree on what to build before code is written. Specs and proposals live in [`openspec/`](openspec/); the project's planning rules are in [`openspec/config.yaml`](openspec/config.yaml).

The repository includes OpenSpec skills for Claude Code (`.claude/skills/`) and other agents (`.agents/skills/`). A typical flow with an AI assistant:

1. `/openspec-propose "add a sql transform operation"` drafts a proposal, design and task list under `openspec/changes/`.
2. Review and refine the proposal; include it in your pull request, or open a pull request with only the proposal to get feedback first.
3. `/openspec-apply-change` implements the tasks.
4. `/openspec-archive-change` merges the agreed specs into `openspec/specs/` once the change is done.

You can also use the CLI directly: run `openspec --help`.

## Using AI assistants

AI-assisted contributions are welcome. You are responsible for every line you submit: read and understand the change, make sure tests cover it, and confirm `make pr-tests` passes. Don't commit secrets, generated `artifacts/` or `output/` folders, or local editor settings.

## Reporting bugs and requesting features

Open a [GitHub issue](https://github.com/m-breslin/dockchain/issues). For bugs, include:

- What you ran (command and pipeline YAML, with any secrets removed)
- What you expected and what happened
- Output of `uv run dockchain --help` and your operating system

## License

By contributing, you agree that your contributions are licensed under the project's [license](LICENSE).
