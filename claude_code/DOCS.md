# Claude Code pour Home Assistant

Claude Code tourne dans un terminal web, depuis le panneau latéral **Claude Code**.
Il démarre dans `/homeassistant` (ton dossier `/config`) et **te demande de valider chaque modification**.

## Première connexion (abonnement Pro/Max)
**Option A, la plus simple :** ouvre le panneau, tape `/login`, choisis « Claude account »,
ouvre le lien affiché, puis colle le code. La connexion est stockée dans `/data` et reste active après les redémarrages.

**Option B, jeton longue durée :** sur un poste où Claude Code est installé, lance `claude setup-token`
et colle le jeton dans l'option **Jeton OAuth Claude** de l'add-on.

## Ce que Claude peut faire
| Commande | Effet | Confirmation |
|---|---|---|
| `ha-check` | Vérifie la configuration | non |
| `ha-logs [n] [motif]` | Journal HA | non |
| `ha-states [regex]` | États des entités | non |
| `ha-services [domaine]` | Services disponibles | non |
| `ha-reload <domaine\|all\|core>` | Recharge (après un check OK) | **oui** |
| `ha-restart` | Redémarre HA Core (après un check OK) | **oui** |
| Édition de fichiers | | **oui**, à chaque fois |

Après chaque édition d'un `.yaml`, la config est vérifiée automatiquement. En cas d'erreur, Claude la reçoit et la corrige.

## Sécurité
- `secrets.yaml`, `.storage/auth*`, `core.config_entries` et `.cloud/` ne peuvent pas être lus (option *Protéger les secrets*).
  Claude ne peut pas modifier `.storage/` ni lire la base `home-assistant_v2.db`.
- Ces règles sont des réglages gérés (`/etc/claude-code/managed-settings.json`) : Claude ne peut pas les modifier.
- Les commandes shell non listées demandent toujours ta confirmation. Avant de valider, vérifie qu'elles ne lisent pas un secret
  (ex. `grep -r password`).
- Le contenu des fichiers lus est envoyé à Anthropic. Les identifiants sont inclus dans les sauvegardes de l'add-on.

## Astuces
- Fermer l'onglet ne coupe pas Claude : la session tmux continue et tu la retrouves en rouvrant le panneau.
- `claude -c` reprend la dernière conversation. `Échap` deux fois revient à un point de contrôle précédent.
- Pense à versionner `/homeassistant` avec git : ajoute `git status` / `git diff` dans *Commandes autorisées sans confirmation*.
- Ajoute un `CLAUDE.md` dans `/homeassistant` pour décrire ta maison (pièces, conventions de nommage, SolarFlow, Frigate…).
