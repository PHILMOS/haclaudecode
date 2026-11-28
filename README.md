# Add-on Home Assistant : Claude Code

Claude Code dans Home Assistant OS (amd64 / aarch64) : terminal web en Ingress, connexion Pro/Max,
validation de chaque modification et vérification automatique de la configuration.

## Installation
**Depuis la boutique (recommandé)** : *Paramètres → Modules complémentaires → Boutique → ⋮ → Dépôts*, ajoute
`https://github.com/PHILMOS/haclaudecode`, puis installe « Claude Code ».

**Add-on local** : copie `claude_code/` dans `/addons/` (Samba ou SSH), puis *Boutique → ⋮ → Rechercher des mises à jour*.
L'add-on apparaît dans « Modules complémentaires locaux ». Le premier build prend quelques minutes.

Voir `claude_code/DOCS.md` pour l'utilisation.

## Structure
```
claude_code/
├── config.yaml, build.yaml, Dockerfile
├── translations/ (fr, en)
└── rootfs/
    ├── run.sh                       # démarrage : options → réglages gérés → ttyd + tmux
    ├── etc/claude-code/CLAUDE.md    # consignes HA pour Claude (gérées)
    ├── etc/tmux.conf
    └── usr/local/bin/               # ha-check, ha-reload, ha-restart, ha-logs, ha-states, ha-services, ha-api, hook
```
