# Changelog

## 0.1.0
- Première version : Claude Code dans un terminal web (Ingress) avec session tmux persistante.
- Connexion Pro/Max (/login ou jeton `claude setup-token`), stockée dans /data.
- Outils `ha-check`, `ha-reload`, `ha-restart`, `ha-logs`, `ha-states`, `ha-services`, `ha-api`.
- Vérification automatique de la config après chaque édition YAML (hook).
- Protection de `secrets.yaml` et des fichiers d'authentification.
