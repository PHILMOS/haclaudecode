# Add-on Home Assistant : Claude Code

[![Ajouter le dépôt à Home Assistant](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2FPHILMOS%2Fhaclaudecode)

Claude Code dans Home Assistant OS : terminal web intégré au panneau latéral, connexion avec un abonnement
Claude Pro/Max, validation de chaque modification et vérification automatique de la configuration.

## Prérequis
- Home Assistant **OS** ou **Supervised** (les add-ons ne sont pas disponibles avec HA Container ou Core).
- Architecture **amd64** ou **aarch64** (Raspberry Pi 4/5 en 64 bits, mini-PC, VM). Les systèmes 32 bits ne sont pas pris en charge.
- 4 Go de RAM recommandés.
- Un abonnement **Claude Pro ou Max** (le plan gratuit ne comprend pas Claude Code), ou une clé API Anthropic.

## 1. Ajouter le dépôt
**En un clic :** clique sur le bouton « Ajouter le dépôt » en haut de cette page, depuis un navigateur connecté à ton Home Assistant.

**Manuellement :**
1. *Paramètres → Modules complémentaires → Boutique des modules complémentaires*.
2. Menu **⋮** en haut à droite → **Dépôts**.
3. Colle `https://github.com/PHILMOS/haclaudecode` → **Ajouter** → **Fermer**.
4. Rafraîchis la page : la section « Claude Code pour Home Assistant (PHILMOS) » apparaît en bas de la boutique.

## 2. Installer
1. Ouvre **Claude Code** → **Installer**. L'image est construite sur ta machine : compte 3 à 10 minutes selon le matériel.
2. Active **Afficher dans la barre latérale** si ce n'est pas déjà fait.
3. Ne démarre pas encore l'add-on : configure d'abord l'authentification (étape 3).

## 3. Se connecter à Claude
### Option recommandée : jeton longue durée
Le jeton évite de copier-coller un code dans le terminal web.

1. Sur un ordinateur où Claude Code est installé
   (`curl -fsSL https://claude.ai/install.sh | bash` ou `npm install -g @anthropic-ai/claude-code`), lance :
   ```bash
   claude setup-token
   ```
2. Connecte-toi dans le navigateur qui s'ouvre. La commande affiche un jeton `sk-ant-oat01-…` : copie-le en entier.
3. Dans HA, ouvre l'add-on → onglet **Configuration** → **Jeton OAuth Claude** → colle le jeton → **Enregistrer**.
4. Onglet **Informations** → **Démarrer**.

### Autre option : `/login` dans le terminal
1. Démarre l'add-on, puis ouvre **Claude Code** dans la barre latérale.
2. Tape `/login` → *Claude account with subscription*.
3. Copie le lien affiché **en maintenant la touche Maj** pendant la sélection (sinon c'est tmux qui sélectionne),
   puis ouvre-le dans ton navigateur. Vérifie que le lien est complet, d'un seul tenant et sans espace.
4. Copie le code d'autorisation, puis colle-le dans le terminal avec **Ctrl+Maj+V** ou clic droit → Coller.
5. Utilise le code tout de suite : chaque nouveau `/login` invalide le précédent.

La connexion est stockée dans `/data`. Elle survit aux redémarrages et aux mises à jour.

## 4. Options de l'add-on
| Option | Défaut | Rôle |
|---|---|---|
| Jeton OAuth Claude | vide | Jeton obtenu avec `claude setup-token` |
| Lancer Claude Code à l'ouverture | oui | Démarre Claude dans `/homeassistant` à l'ouverture du panneau |
| Vérifier la config après chaque édition | oui | Lance la vérification de config HA après chaque modification d'un YAML |
| Protéger les secrets | oui | Interdit la lecture de `secrets.yaml` et des fichiers d'authentification |
| Commandes autorisées sans confirmation | vide | Ex. `git status`, `git diff` |

Après chaque changement d'option, redémarre l'add-on.

## 5. Utilisation
Ouvre **Claude Code** dans la barre latérale et décris ce que tu veux, par exemple :
« Crée une automation qui allume la lumière de l'entrée au coucher du soleil si quelqu'un est à la maison ».

Claude te demande de valider chaque modification de fichier, chaque rechargement et chaque redémarrage.
Fermer l'onglet ne coupe pas la session : tu la retrouves en rouvrant le panneau. `claude -c` reprend la dernière conversation.

Le détail des commandes et des protections est dans [`claude_code/DOCS.md`](claude_code/DOCS.md), aussi visible dans l'onglet *Documentation* de l'add-on.

## Mise à jour
Quand une nouvelle version est publiée (champ `version:` dans `claude_code/config.yaml`), HA la propose dans
*Paramètres → Modules complémentaires*. Pour forcer la vérification : Boutique → **⋮** → **Rechercher des mises à jour**.

## Dépannage
| Problème | Solution |
|---|---|
| Le dépôt ne s'ajoute pas | Le dépôt GitHub doit être **public**. |
| L'add-on n'apparaît pas | Boutique → ⋮ → Rechercher des mises à jour, puis rafraîchis la page (Ctrl+F5). |
| Le build échoue | Consulte *Paramètres → Système → Journaux → Supervisor* et ouvre une issue avec l'erreur. |
| `OAuth error: That code wasn't accepted` | Lien ou code tronqué, ou code d'une tentative précédente : utilise le jeton `claude setup-token` (étape 3). |
| Écran noir dans le panneau | Redémarre l'add-on et consulte l'onglet *Journal*. |

## Installation locale (sans GitHub)
Copie le dossier `claude_code/` dans `/addons/` (via Samba ou `scp -r claude_code root@IP_HA:/addons/`),
puis Boutique → ⋮ → **Rechercher des mises à jour**. L'add-on apparaît dans « Modules complémentaires locaux ».

## Structure du dépôt
```
repository.yaml                      # déclaration du dépôt d'add-ons
claude_code/
├── config.yaml, build.yaml, Dockerfile
├── DOCS.md, CHANGELOG.md
├── translations/ (fr, en)
└── rootfs/
    ├── run.sh                       # démarrage : options → réglages gérés → ttyd + tmux
    ├── etc/claude-code/CLAUDE.md    # consignes HA pour Claude (gérées)
    ├── etc/tmux.conf
    └── usr/local/bin/               # ha-check, ha-reload, ha-restart, ha-logs, ha-states, ha-services, ha-api, hook
```

## Sécurité
Le contenu des fichiers lus par Claude est envoyé à Anthropic. Les identifiants Claude sont inclus dans les sauvegardes
de l'add-on. Relis chaque commande shell avant de la valider.
