#!/usr/bin/env bash
# Post-create script for devcontainer
# Runs automatically after devcontainer is created

set -euo pipefail

echo "🚀 Setting up the dockchain devcontainer with Oh My Zsh + Powerlevel10k..."

# -----------------------------
# Find zsh (fallback if not found)
# -----------------------------
if command -v zsh >/dev/null 2>&1; then
    ZSH_PATH=$(command -v zsh)
else
    echo "⚠️ zsh not found, defaulting to /usr/bin/zsh"
    ZSH_PATH="/usr/bin/zsh"
fi

echo "🔹 Using zsh path: $ZSH_PATH"

# -----------------------------
# Ensure zsh is default shell for current user
# -----------------------------
if [ -x "$ZSH_PATH" ]; then
    echo "🔹 Setting zsh as default shell..."
    sudo chsh -s "$ZSH_PATH" "$(whoami)" || true
else
    echo "⚠️ zsh executable not found at $ZSH_PATH, skipping chsh"
fi

# -----------------------------
# Ensure /etc/shells includes zsh
# -----------------------------
if [ -f /etc/shells ] && ! grep -q "^$ZSH_PATH$" /etc/shells; then
    echo "🔹 Adding $ZSH_PATH to /etc/shells..."
    echo "$ZSH_PATH" | sudo tee -a /etc/shells > /dev/null
fi

# -----------------------------
# Install dockchain in editable mode, with test and lint tools
# -----------------------------
if [ -f pyproject.toml ]; then
    echo "🔹 Installing dockchain (editable) with dev extras..."
    python -m pip install --quiet --upgrade pip
    python -m pip install --quiet -e ".[dev]"
fi

# -----------------------------
# Pre-commit hooks
# -----------------------------
if [ -f .pre-commit-config.yaml ]; then
    echo "🔹 Installing pre-commit hooks..."
    git config --global --add safe.directory "$PWD"
    pre-commit install
fi

# -----------------------------
# OpenSpec CLI (spec-driven planning, see openspec/)
# -----------------------------
if command -v npm >/dev/null 2>&1; then
    echo "🔹 Installing OpenSpec CLI..."
    npm install --global --silent "@fission-ai/openspec@2.3.0" || echo "⚠️ OpenSpec install failed; run: npm i -g @fission-ai/openspec"
fi

# -----------------------------
# gh-stack: stacked pull requests (needs `gh auth login` first)
# -----------------------------
if command -v gh >/dev/null 2>&1; then
    echo "🔹 Installing gh-stack..."
    gh extension install github/gh-stack --pin v0.3.0 \
        || echo "⚠️ gh-stack not installed; run: gh auth login && gh extension install github/gh-stack"
    git config rerere.enabled true
fi

echo ""
echo "✅ DevContainer setup complete!"
echo ""
echo "🎉 Your shell now includes:"
echo "   • Powerlevel10k theme with beautiful icons"
echo "   • Oh My Zsh with git, docker, and python plugins"
echo "   • Python 3.12, dockchain (editable), pytest, ruff, Docker CLI, uv, pre-commit, gitleaks, Trivy, OpenSpec and gh-stack"
echo "   • Custom aliases (dcr, dcs, dcl, t) and zsh configuration"
echo ""
echo "💡 Try: make help"
echo "💡 Tip: If you don't see the Powerlevel10k prompt, run: p10k configure"
echo ""
