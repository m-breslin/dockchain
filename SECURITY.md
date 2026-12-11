# Security policy

## Reporting a vulnerability

Please **don't open a public issue** for a security problem.

Report it privately through GitHub instead: on this repo's **Security** tab, choose **Report a vulnerability**. Include what you found, how to reproduce it, and what an attacker could do with it.

You can expect:

- A reply within **7 days** saying whether we can reproduce it.
- A fix or a plan within **30 days** for confirmed issues, sooner for serious ones.
- Credit in the release notes, if you'd like it.

Please give us a chance to ship a fix before you publish details.

## Supported versions

dockchain is young, so only the latest release on `main` gets security fixes.

## What counts

dockchain runs the commands in the pipeline files you give it, by design. A pipeline you wrote running a command is not a vulnerability. These are:

- dockchain running something that a pipeline file did not ask for.
- Data read by a task (a CSV, an API response, a file name) changing what a command, SQL query or path means.
- Secrets from your environment showing up in logs, run history or `--json` output.
- Anything in this repo's CI that would let a pull request read secrets or push code.

## How this repo protects itself

- Every commit is checked for secrets by gitleaks (pre-commit hook and CI, over the full history).
- Trivy scans dependencies and the devcontainer for known vulnerabilities on every PR and every week.
- CI runs pull requests from forks with read-only access and no secrets: it never uses `pull_request_target`, and every action is pinned to a commit SHA.
- Dependabot opens weekly update PRs for Python packages, GitHub Actions and the devcontainer.
- Every change goes through a pull request reviewed by a code owner (see `.github/CODEOWNERS`).
