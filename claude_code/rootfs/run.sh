#!/usr/bin/with-contenv bashio
# shellcheck shell=bash
set -euo pipefail

export HOME=/data/home
export HA_CONFIG_DIR=/homeassistant
mkdir -p "${HOME}/.claude"

# --- Authentification ---------------------------------------------------------
# Sans jeton : connexion interactive (/login) au premier lancement, stockée dans /data.
# Avec jeton (claude setup-token) : aucune connexion interactive nécessaire.
if bashio::config.has_value 'oauth_token'; then
    CLAUDE_CODE_OAUTH_TOKEN="$(bashio::config 'oauth_token')"
    export CLAUDE_CODE_OAUTH_TOKEN
    bashio::log.info "Authentification via jeton OAuth (abonnement Pro/Max)."
else
    unset CLAUDE_CODE_OAUTH_TOKEN || true
    bashio::log.info "Pas de jeton : utilise /login dans Claude Code au premier lancement."
fi

export HA_AUTO_CHECK=0
bashio::config.true 'auto_check_config' && export HA_AUTO_CHECK=1
export CLAUDE_AUTOSTART=0
bashio::config.true 'autostart_claude' && export CLAUDE_AUTOSTART=1

# --- Réglages gérés (non modifiables depuis Claude Code) ----------------------
protect=false
bashio::config.true 'protect_secrets' && protect=true
extra="$(bashio::config 'extra_allowed_commands' | jq -R . | jq -s 'map(select(length>0) | "Bash(\(.):*)")')"

jq -n --argjson protect "${protect}" --argjson extra "${extra}" '
{
  env: { DISABLE_AUTOUPDATER: "1", USE_BUILTIN_RIPGREP: "0" },
  permissions: {
    defaultMode: "default",
    allow: ([
      "Bash(ha-check)", "Bash(ha-logs)", "Bash(ha-logs:*)",
      "Bash(ha-states)", "Bash(ha-states:*)", "Bash(ha-services)", "Bash(ha-services:*)"
    ] + $extra),
    ask: [ "Bash(ha-reload:*)", "Bash(ha-restart)", "Bash(ha-restart:*)" ],
    deny: ([
      "Edit(//homeassistant/.storage/**)",
      "Read(//homeassistant/home-assistant_v2.db*)"
    ] + (if $protect then [
      "Read(//homeassistant/secrets.yaml)",
      "Edit(//homeassistant/secrets.yaml)",
      "Read(//homeassistant/.storage/auth)",
      "Read(//homeassistant/.storage/auth_provider.homeassistant)",
      "Read(//homeassistant/.storage/core.config_entries)",
      "Read(//homeassistant/.cloud/**)",
      "Bash(cat //homeassistant/secrets.yaml)",
      "Bash(cat secrets.yaml)"
    ] else [] end))
  },
  hooks: {
    PostToolUse: [
      { matcher: "Edit|MultiEdit|Write",
        hooks: [ { type: "command", command: "/usr/local/bin/ha-hook-check", timeout: 180 } ] }
    ]
  }
}' > /etc/claude-code/managed-settings.json

# Passer l'onboarding visuel au premier lancement
[ -f "${HOME}/.claude.json" ] || echo '{"hasCompletedOnboarding":true,"theme":"dark"}' > "${HOME}/.claude.json"

# Variables pour les shells ouverts dans tmux
{
    echo "export HOME=${HOME}"
    echo "export HA_CONFIG_DIR=${HA_CONFIG_DIR}"
    echo "export HA_AUTO_CHECK=${HA_AUTO_CHECK}"
    echo "export CLAUDE_AUTOSTART=${CLAUDE_AUTOSTART}"
    echo "export PATH=/usr/local/bin:\$PATH"
} > /etc/profile.d/claude-code.sh

bashio::log.info "Claude Code $(claude --version 2>/dev/null || echo '?') prêt. Ouvre le panneau « Claude Code »."

exec ttyd \
    --port 7681 \
    --writable \
    --ping-interval 30 \
    -t fontSize=14 \
    -t titleFixed="Claude Code" \
    -t disableLeaveAlert=true \
    tmux -f /etc/tmux.conf new-session -A -s claude /usr/local/bin/claude-session
