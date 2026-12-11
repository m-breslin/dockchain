# dockchain

**Tiny YAML pipelines with a memory. For people, and for AI agents.**

```text
     \|/
   .-'^'-.
  / o   o \     < Ahoy! Barnaby here. Point me at a pipeline.
 |   \_/   |
 '-._____.-'
~~~~~~~~~~~~~
```

dockchain is a small ETL orchestrator you drive from a terminal. You describe the steps in a YAML file, run one command, and dockchain runs them in order, retries what fails, and writes down exactly what happened in a ledger you can search, replay and build on.

It's light enough to run on a Raspberry Pi, and simple enough that an AI agent can install it and run its own data work, with no LLM needed to run anything.

**Describe. Run. Remember. Replay.**

> [!NOTE]
> Early days: the repo foundation is in place, and the features below land one PR at a time. [Project status](#project-status) shows what works today.

---

## What is this?

- **Airflow-style pipelines, without the platform:** tasks, dependencies, retries, timeouts and schedules, from one YAML file. No web server, no database server, no workers.
- **A ledger of every run:** the exact pipeline file, its params, every task's logs, and a fingerprint of every output. Ask what happened last Tuesday and get an answer, not a guess.
- **Replay from the broken step:** fix the bug, rerun only what failed and what comes after it, and reuse everything that already worked.
- **Built-in steps:** fetch a URL, CSV to JSON and back, filter, dedupe, load into SQLite, query. Many pipelines need no code at all.
- **Barnaby:** a barnacle who watches your runs in a live terminal dashboard. He's glued to the dock, like your run history.

## Made for AI agents, too

LLM agents are good at deciding *what* to do with data and unreliable at doing it the same way twice. dockchain splits the two:

```mermaid
flowchart LR
  A[Agent or person] -- writes --> Y[pipeline.yaml]
  Y --> V[dockchain validate --json]
  V --> R[dockchain run --json]
  R --> L[(Ledger)]
  L -- compact JSON --> A
```

- **The agent plans; dockchain executes.** The model writes or edits a YAML file. The run itself is plain, deterministic code: the same file and params do the same thing every time, with or without an agent involved.
- **The ledger is the agent's memory between sessions.** A new session can look up what ran, what failed, which outputs exist and what they were made from, instead of starting from scratch.
- **Results are small on purpose.** Every command takes `--json` and returns a short summary (status, counts, file paths, errors), not the data itself, so reading a result costs few tokens. Full logs are there when they're needed.
- **No keyboard needed.** Clear exit codes, no prompts, plain output when there's no terminal.
- **Comes with a guide.** `dockchain agent-guide` prints how to write, run and inspect pipelines, and the repo ships it as a Claude skill.

## A taste

```yaml
# pipelines/orders/pipeline.yaml
name: orders
params: {min_amount: 10}

tasks:
  copy_input:
    python: dockchain.steps:copy_in
    with: {src: data/orders.csv, to: orders.csv}

  parse:
    python: dockchain.steps:csv_to_json
    with: {src: orders.csv, to: orders.json}
    needs: [copy_input]

  only_paid:
    python: dockchain.steps:filter_rows
    with:
      src: orders.json
      to: paid.json
      where: [{column: status, op: "==", value: paid}]
    needs: [parse]

  load:
    python: dockchain.steps:sqlite_load
    with: {src: paid.json, db: orders.db, table: orders}
    needs: [only_paid]
    retries: 2
```

```bash
dockchain validate pipelines/orders        # every problem at once, not just the first
dockchain run pipelines/orders             # live dashboard, Barnaby included
dockchain status last --json               # what happened, as a short summary
dockchain replay last --from load          # rerun just the broken part
```

Tasks can also be any shell command (`run:`), your own Python function (`python: my_steps:clean`), or a Docker image (`image:`).

## Core principles

- **Small:** three dependencies (PyYAML, click, rich). Everything else is the Python standard library.
- **Runs anywhere Python 3.10+ does:** Linux, macOS, Windows, and a Raspberry Pi. Slower on a Pi, never broken on one.
- **Files, not servers:** the ledger is SQLite plus plain folders. Back it up by copying it.
- **Deterministic by default:** no network calls or model calls unless a step you wrote asks for one.
- **Readable code:** a junior engineer should be able to read any file top to bottom. See [CLAUDE.md](CLAUDE.md).
- **Free and open:** Apache-2.0, no paid tier.

## Technology

| Component | Technology |
|---|---|
| Language | Python 3.10+ |
| Pipeline files | YAML (PyYAML), with a JSON Schema for editors and agents |
| CLI | click |
| Terminal UI | rich |
| Ledger | SQLite and plain files |
| Containers (optional) | Docker, for `image:` tasks |
| Tests | pytest, on Linux, Windows, macOS and ARM |
| CI | GitHub Actions, gitleaks, Trivy |

## Project status

![Status: early](https://img.shields.io/badge/status-early-yellow)

The repo foundation is in place. The engine is built and tested in a prototype and lands one reviewable PR at a time, each about 500 lines.

| # | Step | Status |
|---|---|---|
| 0 | Repo, devcontainer, CI, security scans, OpenSpec | ✅ Done |
| 1 | Pipeline YAML format, validation and JSON Schema | ⚪ Not started |
| 2 | Run engine: shell, Python and Docker tasks, retries, timeouts | ⚪ Not started |
| 3 | Ledger: run history, output fingerprints, replay from a task | ⚪ Not started |
| 4 | CLI with `--json` on every command | ⚪ Not started |
| 5 | Barnaby's live dashboard | ⚪ Not started |
| 6 | Agent toolkit: built-in steps, `agent-guide`, Claude skill | ⚪ Not started |
| 7 | Scheduler and examples (CSV cleanup, weather, Pi temperature, Docker) | ⚪ Not started |
| 8 | Raspberry Pi guide and first release | ⚪ Not started |

### Ideas we're exploring

Not promised yet. Each would start as an OpenSpec proposal:

- **A ledger in your home folder** (`~/.dockchain`) shared by every project, with `dockchain recall` to search past runs.
- **Schema fingerprints:** notice when a source's columns or types change between runs, before it breaks a load.
- **Skip unchanged work:** reuse a step's output when its inputs and code haven't changed.
- **`dockchain profile --json`:** a short summary of a dataset (columns, types, nulls, ranges) for an agent to read instead of the raw rows.
- **Quarantine bad rows** into their own file instead of failing the whole run.
- **An MCP server** for agents that prefer tools over a CLI.

Have a use case? [Open an issue](https://github.com/m-breslin/dockchain/issues).

## Contributing

Pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) gets you set up in one click with the devcontainer, and [CLAUDE.md](CLAUDE.md) has the house rules for people and AI agents alike.

Found a security problem? Please report it privately, as described in [SECURITY.md](SECURITY.md).

## License

[Apache-2.0](LICENSE). Barnaby is an original character made for this project.
