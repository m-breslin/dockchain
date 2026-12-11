# ---------------------------------------------------------
# dockchain shortcuts. Run `make` to list them.
# ---------------------------------------------------------

.DEFAULT_GOAL := help
.PHONY: help install hooks test lint scan scan-secrets scan-vulns

help: ## List the available commands
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "} {printf "  %-14s %s\n", $$1, $$2}'

install: ## Install dockchain (editable) with test and lint tools
	python -m pip install -e ".[dev]"

hooks: ## Install the git pre-commit hooks
	pre-commit install

test: ## Run the test suite
	python -m pytest -q

lint: ## Run every pre-commit check on every file
	pre-commit run --all-files

scan: scan-secrets scan-vulns ## Run the same security scans as CI

scan-secrets: ## Scan all git history for leaked secrets (gitleaks)
	gitleaks git --redact .

scan-vulns: ## Scan dependencies and Dockerfiles (Trivy)
	trivy fs --config trivy.yaml .
