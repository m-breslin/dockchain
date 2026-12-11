# -------------------------------------------------
# Base: official Python 3.12 on Debian Bookworm
# dockchain supports 3.9+; 3.12 is what the dev setup and CI's main job use.
# -------------------------------------------------
FROM python:3.12-bookworm

# -----------------------------
# Define HOME
# -----------------------------
ENV HOME=/root
ENV PATH="$HOME/.local/bin:$PATH"

# -----------------------------
# System setup
# Docker CLI comes from the docker-outside-of-docker feature, not from here.
# -----------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    zsh git curl wget sudo vim ca-certificates dos2unix openssh-client \
    lsb-release gnupg unzip jq sqlite3 make \
 && rm -rf /var/lib/apt/lists/*

# -----------------------------
# Install Oh My Zsh + Powerlevel10k via zsh-in-docker
# -----------------------------
# Download first so a failed download fails the build instead of running an empty script.
RUN wget -qO /tmp/zsh-in-docker.sh https://github.com/deluan/zsh-in-docker/releases/download/v1.2.1/zsh-in-docker.sh \
 && sh /tmp/zsh-in-docker.sh \
    -p git \
    -p docker \
    -p python \
 && rm /tmp/zsh-in-docker.sh

# -----------------------------
# Install uv, then pre-commit as a global tool
# -----------------------------
RUN curl -LsSf -o /tmp/uv-install.sh https://github.com/astral-sh/uv/releases/download/0.13.13/uv-installer.sh \
 && sh /tmp/uv-install.sh \
 && rm /tmp/uv-install.sh \
 && uv tool install "pre-commit==4.7.0"

# -----------------------------
# Install gitleaks and Trivy (same versions as the Security workflow)
# Checksum-verified because Trivy's release channel was hijacked in March 2026.
# -----------------------------
ARG GITLEAKS_VERSION=8.30.1
ARG TRIVY_VERSION=0.77.0
RUN case "$(dpkg --print-architecture)" in \
      arm64) GITLEAKS_ARCH=arm64; TRIVY_ARCH=ARM64 ;; \
      *)     GITLEAKS_ARCH=x64;   TRIVY_ARCH=64bit ;; \
    esac \
 && cd /tmp \
 && GITLEAKS_FILE="gitleaks_${GITLEAKS_VERSION}_linux_${GITLEAKS_ARCH}.tar.gz" \
 && curl -fsSLO "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/${GITLEAKS_FILE}" \
 && curl -fsSLO "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_checksums.txt" \
 && grep " ${GITLEAKS_FILE}$" "gitleaks_${GITLEAKS_VERSION}_checksums.txt" | sha256sum -c - \
 && tar -xzf "${GITLEAKS_FILE}" -C /usr/local/bin gitleaks \
 && TRIVY_FILE="trivy_${TRIVY_VERSION}_Linux-${TRIVY_ARCH}.tar.gz" \
 && curl -fsSLO "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/${TRIVY_FILE}" \
 && curl -fsSLO "https://github.com/aquasecurity/trivy/releases/download/v${TRIVY_VERSION}/trivy_${TRIVY_VERSION}_checksums.txt" \
 && grep " ${TRIVY_FILE}$" "trivy_${TRIVY_VERSION}_checksums.txt" | sha256sum -c - \
 && tar -xzf "${TRIVY_FILE}" -C /usr/local/bin trivy \
 && rm -f /tmp/gitleaks_* /tmp/trivy_*

# -----------------------------
# Copy dotfiles from repo root (dotfiles/)
# -----------------------------
COPY dotfiles/zsh/.zshrc $HOME/.zshrc
COPY dotfiles/zsh/.p10k.zsh $HOME/.p10k.zsh
COPY dotfiles/zsh/aliases.zsh $HOME/.aliases
COPY dotfiles/git/gitconfig /etc/gitconfig
RUN dos2unix $HOME/.zshrc $HOME/.p10k.zsh $HOME/.aliases /etc/gitconfig

# -----------------------------
# Shared git settings live in /etc/gitconfig. Drop the placeholder [user]
# so your name and email come from the host ~/.gitconfig VS Code copies in.
# -----------------------------
RUN git config --system --remove-section user || true

# -----------------------------
# Set Zsh as default shell
# -----------------------------
SHELL ["/usr/bin/zsh", "-c"]
CMD ["zsh"]
