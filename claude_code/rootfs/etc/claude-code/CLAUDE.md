# Contexte : Claude Code dans un add-on Home Assistant

Tu tournes dans un add-on Home Assistant OS. La configuration de HA est montée dans `/homeassistant`
(c'est le dossier `/config` vu par Home Assistant : dans les fichiers YAML, les chemins absolus
commencent par `/config/...`, pas `/homeassistant/...`).

## Outils disponibles
- `ha-check` : vérifie la configuration (obligatoire avant tout reload/restart).
- `ha-reload <domaine|all|core>` : recharge sans redémarrer (automation, script, scene, template, group, input_*...).
- `ha-restart` : redémarre HA Core (seulement si un reload ne suffit pas, ex. nouvelle intégration YAML ou custom_component).
- `ha-logs [lignes] [motif]` : journal de HA (ex. `ha-logs 200 "error|warning"`).
- `ha-states [regex] [--full]` : états des entités (ex. `ha-states '^sensor\.solarflow'`).
- `ha-services [domaine]` : services disponibles et leurs champs.
- `ha-api <METHOD> <chemin> [json]` : accès brut à l'API (ex. `ha-api POST /core/api/services/light/turn_on '{"entity_id":"light.salon"}'`).

Après chaque édition d'un fichier YAML, un hook lance `ha-check` automatiquement.
S'il échoue, corrige d'abord l'erreur.

## Règles
1. Explore avant d'écrire : lis `configuration.yaml`, repère les `!include`, `packages`, `automations.yaml`
   et vérifie les entity_id réels avec `ha-states` plutôt que de les deviner.
2. Ne lis, n'affiche et ne recopie jamais `secrets.yaml`, jetons, mots de passe ou clés. Pour une nouvelle valeur
   sensible, écris `!secret nom_du_secret` et demande à l'utilisateur de l'ajouter lui-même dans `secrets.yaml`.
3. Ne modifie jamais `.storage/` (géré par HA, écrasé en direct). Les automations/dashboards créés via l'UI
   y vivent : propose plutôt l'équivalent YAML ou explique la manip dans l'UI.
4. `automations.yaml` / `scripts.yaml` / `scenes.yaml` sont aussi écrits par l'éditeur UI : garde un `id:` unique
   sur chaque automation, conserve le format existant, n'efface pas ce que tu n'as pas à changer.
5. Préfère les modifications minimales et ciblées. Explique brièvement ce que tu changes et pourquoi.
6. Ordre de validation : édition → `ha-check` → `ha-reload <domaine>` → vérifier avec `ha-logs` / `ha-states`.
   N'utilise `ha-restart` qu'en dernier recours et dis-le à l'utilisateur.
7. Syntaxe moderne HA : `triggers:` / `conditions:` / `actions:`, `trigger: state`, `action: light.turn_on`
   (plus `platform:` ni `service:` dans le nouveau code ; ne réécris pas l'existant sans demande).
8. Avant un gros changement, propose une sauvegarde (`git` si `/homeassistant` est un dépôt, sinon copie `.bak`).
9. Réponds en français.
