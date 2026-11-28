ARG BUILD_FROM
FROM ${BUILD_FROM}

ARG CLAUDE_CODE_VERSION=latest

# Alpine/musl : Claude Code a besoin de libgcc, libstdc++ et ripgrep système.
# Node 22 (Alpine 3.21) pour le paquet npm.
RUN apk add --no-cache \
        bash curl jq git tmux ttyd ripgrep \
        nodejs npm libgcc libstdc++ \
        nano less ncurses-terminfo-base openssh-client \
    && npm install -g --include=optional "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    && npm cache clean --force \
    && claude --version

COPY rootfs /
RUN chmod a+x /run.sh /usr/local/bin/*

# HOME persistant (/data) : la connexion Pro/Max survit aux redémarrages
ENV HOME=/data/home \
    TERM=xterm-256color \
    LANG=C.UTF-8 \
    DISABLE_AUTOUPDATER=1 \
    USE_BUILTIN_RIPGREP=0

CMD [ "/run.sh" ]
