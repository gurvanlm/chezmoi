# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

This is a [chezmoi](https://www.chezmoi.io/) dotfiles repository. Chezmoi manages dotfiles across machines by storing them in this source directory (`~/.local/share/chezmoi/`) and applying them to the home directory.

## Key Commands

- `chezmoi apply` — apply changes from this repo to the home directory
- `chezmoi diff` — preview what `apply` would change
- `chezmoi add ~/.<file>` — add a dotfile to this repo
- `chezmoi edit ~/.<file>` — edit a managed file in this repo
- `chezmoi cd` — open a shell in this source directory
- `chezmoi data` — view template data (useful when editing `.tmpl` files)

## Chezmoi File Naming Conventions

Files in this repo use chezmoi's naming scheme — they are **not** named the same as their targets:

- `dot_` prefix → `.` (e.g., `dot_bashrc` → `~/.bashrc`)
- `private_` prefix → file gets `0600` permissions
- `executable_` prefix → file gets executable bit
- `run_` prefix → script that runs on `chezmoi apply` (not installed as a file)
- `run_once_` / `run_onchange_` → run scripts with execution tracking
- `.tmpl` suffix → Go template, rendered using `chezmoi data`
- `modify_` prefix → script that modifies an existing file rather than replacing it

Directories use the same `dot_` and `private_` conventions.

## Installation Scripts Pattern

Les scripts d'installation sont sélectifs : l'utilisateur choisit quoi installer via `chezmoi init`.

- `.chezmoi.toml.tmpl` contient les prompts (`promptBoolOnce`) → stockés dans `~/.config/chezmoi/chezmoi.toml` sous `[data]`
- Les scripts sont dans `.chezmoiscripts/` (dossier spécial chezmoi, pas créé dans `~`)
- Chaque script est un `run_onchange_XX-install-<nom>.sh.tmpl` conditionné par `{{- if .<variable> }}...{{- end }}`
- Quand la variable est `false`, le template rend un contenu vide → chezmoi ne l'exécute pas
- Cibles : Debian/Ubuntu (serveur et desktop)
- Les outils desktop (wezterm, vscode, eclipse, obsidian, dbeaver, chatbox, gittyup, steam) sont conditionnés à la présence d'une session graphique (XDG_SESSION_TYPE ou DISPLAY)

**Pour ajouter un nouveau script d'installation :**
1. Ajouter un `promptBoolOnce` dans `.chezmoi.toml.tmpl`
2. Créer `.chezmoiscripts/run_onchange_XX-install-<nom>.sh.tmpl` avec le garde `{{- if .<variable> }}`
3. Utiliser le numéro XX suivant pour l'ordre d'exécution
4. **Ajouter l'outil dans `dot_local/bin/executable_tools-update`** (tableau `TOOLS`) pour le suivi des mises à jour

**Scripts perso :** placés dans `dot_local/bin/executable_<nom>` → installés dans `~/.local/bin/`

## Installed Tools

### Shell & Prompt
| Script | Outil | Méthode | Sudo |
|--------|-------|---------|------|
| 00 | **zsh** | apt | oui |
| 02 | **starship** (prompt Tokyo Night) | binaire GitHub → `~/.local/bin/` | non |
| 03 | **sheldon** (plugin manager zsh) | binaire GitHub → `~/.local/bin/` | non |

**Plugins zsh** (gérés par sheldon via `dot_config/sheldon/plugins.toml`) :
- zsh-autosuggestions, zsh-syntax-highlighting, zsh-completions, zsh-history-substring-search, fzf-tab

### CLI Tools (script 04)
Binaires GitHub dans `~/.local/bin/` (sans sudo) + quelques paquets apt :
- **jq** — processeur JSON (apt)
- **tealdeer** — pages man simplifiées, commande `tldr` (apt)
- **direnv** — variables d'env par dossier projet (apt)
- **fzf** — fuzzy finder (Ctrl+R, Ctrl+T, Alt+C)
- **eza** — remplacement ls avec icônes
- **bat** — remplacement cat avec syntax highlighting (thème Tokyo Night)
- **fd** — remplacement find
- **ripgrep** (rg) — remplacement grep
- **zoxide** — remplacement cd intelligent
- **yazi** — file manager terminal (thème Tokyo Night)
- **lazygit** — interface git interactive (thème Tokyo Night)
- **lazydocker** — interface docker interactive
- **btop** — moniteur système (thème Tokyo Night)
- **dust** — remplacement du (espace disque en arbre)
- **duf** — remplacement df (partitions en tableau)
- **glow** — rendu Markdown dans le terminal
- **httpie** — requêtes HTTP lisibles, commande `http` (apt)

### SDK & Langages
| Script | Outil | Méthode | Sudo |
|--------|-------|---------|------|
| 05 | **SDKMAN** (Java LTS + Maven) | script officiel → `~/.sdkman/` | non (sauf zip/unzip) |
| 11 | **nvm** (Node.js LTS + npm-check-updates) | script officiel → `~/.nvm/` | non |
| 12 | **uv** (Python package manager) | script officiel → `~/.local/bin/` | non |

### Desktop — Terminal & Éditeurs
| Script | Outil | Méthode | Sudo |
|--------|-------|---------|------|
| 01 | **WezTerm** (terminal, Tokyo Night, JetBrains Mono NF) | dépôt APT fury.io | oui |
| 06 | **Eclipse RCP** | tarball eclipse.org → `~/.local/share/eclipse/` | non |
| 08 | **VS Code** | dépôt APT Microsoft | oui |
| 09 | **Extensions VS Code** | `code --install-extension` | non |
| 17 | **Neovim** + lazy.nvim + plugins | binaire GitHub → `~/.local/` | non |
| 20 | **claude-history** (TUI sessions Claude Code, fuzzy search + resume) | tarball GitHub → `~/.local/bin/` (+ `lib/` onnxruntime) | non |
| 21 | **rtk** (Rust Token Killer, proxy CLI branché en hook Claude Code) | tarball GitHub `rtk-ai/rtk` → `~/.local/bin/` | non |

**Extensions VS Code** : Tokyo Night, Volar (Vue), Java, Java Debug, Maven, Rainbow CSV, Markdown Mermaid

**Plugins Neovim** (gérés par lazy.nvim via `dot_config/nvim/lua/plugins/`) :
- tokyonight.nvim (thème), nvim-treesitter (syntax highlighting), telescope.nvim (fuzzy finder)
- neo-tree.nvim (file tree), gitsigns.nvim (git gutter), lualine.nvim (status bar)
- indent-blankline.nvim (guides), nvim-autopairs (auto-fermeture)

### Desktop — Outils
| Script | Outil | Méthode | Sudo |
|--------|-------|---------|------|
| 07 | **Docker** + Compose + BuildX | dépôt APT Docker officiel | oui |
| 10 | **Obsidian** + clone vault `~/brain` | .deb GitHub releases | oui |
| 13 | **DBeaver CE** | dépôt APT officiel dbeaver.io | oui |
| 14 | **ChatBox** (AI client) | .deb depuis chatboxai.app | oui |
| 15 | **Gittyup** (git GUI) | AppImage GitHub → `~/.local/bin/` | non |
| 16 | **tmux** + TPM + plugins | apt + git clone | oui |
| 22 | **Steam** (+ arch i386, libs 32 bits, Mesa) | .deb officiel Valve (ajoute le dépôt repo.steampowered.com) | oui |

### Post-install
| Script | Action |
|--------|--------|
| 99 | Rebuild cache bat (thèmes) |

## Managed Config Files

| Fichier chezmoi | Cible | Description |
|----------------|-------|-------------|
| `dot_zshrc` | `~/.zshrc` | Config zsh (plugins, aliases, init outils) |
| `dot_gitconfig` | `~/.gitconfig` | Git config (identité, aliases, pager bat) |
| `dot_zprofile` | `~/.zprofile` | Variables d'env login shell (EDITOR, LANG) |
| `dot_config/starship.toml` | `~/.config/starship.toml` | Prompt Tokyo Night (hostname SSH, Java) |
| `dot_config/sheldon/plugins.toml` | `~/.config/sheldon/plugins.toml` | Plugins zsh |
| `dot_config/wezterm/wezterm.lua` | `~/.config/wezterm/wezterm.lua` | Terminal (Tokyo Night, police, Shift+Enter) |
| `dot_config/tmux/tmux.conf` | `~/.config/tmux/tmux.conf` | Tmux (Tokyo Night, Ctrl+Space prefix, plugins, popups, bordures) |
| `dot_config/lazygit/config.yml` | `~/.config/lazygit/config.yml` | Lazygit thème Tokyo Night |
| `dot_config/git/ignore` | `~/.config/git/ignore` | Gitignore global (.env, node_modules, .idea...) |
| `dot_config/bat/themes/` | `~/.config/bat/themes/` | Thème bat Tokyo Night |
| `dot_config/yazi/theme.toml` | `~/.config/yazi/theme.toml` | Thème yazi Tokyo Night |
| `dot_config/Code/User/settings.json` | `~/.config/Code/User/settings.json` | VS Code settings (Tokyo Night) |
| `dot_config/mimeapps.list` | `~/.config/mimeapps.list` | Associations MIME XDG (`.md` → VS Code, handlers chatbox/claude-cli) |
| `dot_config/nvim/` | `~/.config/nvim/` | Neovim config (lazy.nvim, Tokyo Night, plugins) |
| `dot_claude/modify_settings.json` | `~/.claude/settings.json` | Claude Code (permissions, hooks rtk + anti-trailer + notification, statusLine). Script `modify_` : base versionnée fusionnée avec le fichier local, dont les clés locales (`autoMode`, infra Edgemind) ne sont **jamais** versionnées |
| `dot_claude/hooks/executable_no-assistant-trailer.sh` | `~/.claude/hooks/no-assistant-trailer.sh` | Hook PreToolUse : refuse un message git portant une attribution à l'assistant |
| `dot_claude/hooks/executable_notify.sh` | `~/.claude/hooks/notify.sh` | Hook Notification : `notify-send` quand Claude attend une permission ou a fini (inactif) ; muet sans `notify-send` |
| `dot_claude/agents/` | `~/.claude/agents/` | Sous-agents sur Haiku : `Explore` (remplace l'intégré, qui tourne sur le modèle principal) et `log-analyst` (builds, tests, CI) |
| `dot_claude/skills/` | `~/.claude/skills/` | Skills chargés à la demande : `commit` (message court, sans attribution) et `mr` (MR GitLab par ID numérique, `Closes #N`, suivi des tickets) |
| `dot_claude/executable_statusline.sh` | `~/.claude/statusline.sh` | Status line Tokyo Night (dossier, branche git, modèle, % contexte, % session 5h + reset) |
| `dot_claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Instructions globales Claude (inclut RTK, env-tokens, feedback via `@`) |
| `dot_claude/private_RTK.md` | `~/.claude/RTK.md` | Référence RTK (Rust Token Killer) |
| `dot_claude/env-tokens.md` | `~/.claude/env-tokens.md` | Doc d'usage des tokens d'env (GITLAB_TOKEN, SONAR_TOKEN) — pas de valeurs |
| `dot_claude/feedback.md` | `~/.claude/feedback.md` | Règles de travail Claude toujours chargées (pas de `git push`, pas d'artifact, pas de trailer) ; le détail MR est dans le skill `mr` |
| `dot_m2/settings.xml.tmpl` | `~/.m2/settings.xml` | Maven settings (Nexus credentials via template) |
| `private_dot_ssh/private_config.tmpl` | `~/.ssh/config` | SSH config (GitHub, GitLab, serveurs) |
| `dot_local/bin/executable_tools-update` | `~/.local/bin/tools-update` | Script de vérification/mise à jour des outils |
| `dot_local/bin/executable_tmux-sessionizer` | `~/.local/bin/tmux-sessionizer` | Picker fzf de session tmux + restauration resurrect au boot |
| `dot_local/bin/executable_brain-note` | `~/.local/bin/brain-note` | Sélecteur fuzzy d'une note du coffre `~/brain` (fzf + preview bat) |
| `dot_local/bin/executable_tmux-cheatsheet` | `~/.local/bin/tmux-cheatsheet` | Antisèche tmux (popup `prefix ?`, couleurs Tokyo Night) |
| `dot_local/bin/executable_tmux-popup-close` | `~/.local/bin/tmux-popup-close` | Ferme les popups tmux bloqués (bouton panique WezTerm `Ctrl+Maj+Échap`) |

## tmux — conventions & pièges

Prefix : `Ctrl+Space`.

### Nommage des sessions

Les sessions sont **préfixées d'un index à deux chiffres** pour imposer un ordre
d'affichage stable : outils transverses d'abord, puis les projets par ordre
alphabétique.

```
01-MISC  02-BRAIN  03-Chezmoi  04-andromeda  05-badtreeps  06-COD3S …
```

- `choose-tree` trie **par activité par défaut, pas par nom** : le préfixe seul
  ne suffit pas, d'où le `-O name` sur `prefix s` et `prefix w`.
- Le zéro-padding évite que `10-` se classe entre `01-` et `02-`.
- Les noms de sessions ne sont **pas** de la config : ils vivent dans la
  sauvegarde tmux-resurrect, restaurée au boot par `tmux-sessionizer`. Après un
  renommage, forcer une sauvegarde :
  `~/.config/tmux/plugins/tmux-resurrect/scripts/save.sh`

### Popups flottants (`display-popup`, built-in)

Pour les outils « j'ouvre / je fais / je ferme », sans casser le layout :

| Touche | Outil |
|--------|-------|
| `prefix g` | lazygit |
| `prefix D` | lazydocker (`d` seul = detach, ne pas écraser) |
| `prefix e` | yazi |
| `prefix t` | btop |
| `prefix Entrée` | shell scratch |
| `prefix b` | notes du coffre `~/brain` (script `brain-note`) |
| `prefix ?` | antisèche des raccourcis (script `tmux-cheatsheet`) |

La logique non triviale d'un popup va dans un **script de `dot_local/bin/`**
(cf. `brain-note`) plutôt qu'inline dans `tmux.conf` : l'échappement
`\$(...)` / `\${VAR}` y est fragile.

`prefix ?` **surcharge** le `list-keys` par défaut de tmux. `prefix h` étant
déjà pris (`select-pane -L`), l'aide est bindée sur `?` (touche « aide »
naturelle). Le contenu de l'antisèche vit dans le script `tmux-cheatsheet`.

### Popup bloqué — bouton panique

Un popup appartient au **client**, pas à la session : les touches partent
directement au process du popup et le prefix n'y est **pas** traité. Si ce
process cesse de lire l'entrée, plus rien ne ferme le popup depuis l'intérieur
(ni prefix, ni `q`, ni `Ctrl-C`) — aucun binding tmux ne peut servir de secours.

La parade vit donc **au-dessus de tmux**, dans WezTerm, qui intercepte le
raccourci avant lui : `Ctrl+Maj+Échap` → script `tmux-popup-close`.

```bash
tmux display-popup -C -c /dev/pts/N   # -C ferme les popups du client N
```

`-C` ne touche **que** les popups : aucune fenêtre, aucun pane, aucun process
de la session n'est affecté. Le script boucle sur tous les clients ; il reste
utilisable à la main depuis n'importe quel autre terminal.

### Pièges connus

- **tokyo-night-tmux écrase certaines options** (ex. `pane-border-style`). Les
  réglages qui doivent gagner sont placés **après l'init TPM**, en fin de fichier.
- **`allow-passthrough on` + `update-environment TERM/TERM_PROGRAM`** sont requis
  par yazi (previews) ; effet seulement au **ré-attach** du client.
- **yazi en popup** affiche un bref « Terminal response timeout » : yazi sonde le
  terminal et la réponse ne revient pas à travers la couche popup. Cosmétique
  (yazi s'ouvre normalement), **aucune option yazi pour le désactiver** ;
  passthrough et injection de l'identité `TERM_PROGRAM`/`WEZTERM_*` testés sans
  effet. Assumé tel quel — ne pas re-creuser.

## Docker — stockage déporté sur `/home`

La racine `/` est une petite partition LVM (55 Go) séparée de `/home` (850 Go).
Le stockage Docker vit donc **hors de `/`**, mais cela demande **deux réglages
distincts**, pas un seul :

| Fichier (hors chezmoi, sous `/etc`) | Clé | Valeur |
|---|---|---|
| `/etc/docker/daemon.json` | `data-root` | `/home/docker` |
| `/etc/containerd/config.toml` | `root` | `/home/containerd` |

⚠️ **Le `data-root` de Docker ne suffit pas depuis Docker 29.** Le moteur utilise
désormais le *containerd image store* (`Storage Driver: overlayfs`,
`driver-type: io.containerd.snapshotter.v1`) : les **couches d'images** ne sont
plus sous `data-root` mais sous le `root` de **containerd**, qui est un service
séparé avec sa propre config. Déporter seulement `data-root` laisse donc le plus
gros sur `/` — c'était le cas ici : 31 Go dans `/var/lib/containerd` (24 Go de
snapshots overlayfs + 6,8 Go de blobs) pendant que `/` saturait à 91 %.

Symptôme de diagnostic : un écart massif entre `df` (utilisé réel) et
`du -xhd1 /` lancé **sans sudo** — `/var/lib/containerd` est en `0700 root:root`,
donc invisible pour l'utilisateur. Toujours refaire le `du` en root.

Pour une migration, la copie **doit** se faire en `rsync -aHAX` : `-X` porte
l'attribut étendu `trusted.overlay.opaque` des répertoires « opaques » du
snapshotter. Sans lui, la copie réussit sans erreur mais les images sont
**silencieusement corrompues**. Et `docker images` ne le détecte pas (il ne lit
que des métadonnées) : seul un `docker run` réel monte l'overlay et valide.

Note : `containerd config dump` émet un `WARN Configuration migrated from
version 0` — préexistant, dû à l'absence de `version = 3` dans le fichier livré
par le paquet Docker. Bénin, sans rapport avec la clé `root`.

## Secrets Management

Les secrets ne sont pas versionnés dans git :
- `~/.config/chezmoi/chezmoi.toml` (local) → injectés via templates `.tmpl` : `nexusUser` / `nexusPassword`
- `~/.config/env-secrets` → tokens exportés dans le shell (ex: `GITHUB_TOKEN`), sourcé par `.zshrc`
- Pour de futurs secrets, envisager l'intégration Bitwarden de chezmoi.

## Theme

Le thème visuel choisi est **Tokyo Night**. Tous les outils doivent suivre cette palette quand c'est possible (starship, wezterm, éditeurs, etc.).

Couleurs principales Tokyo Night :
- Bleu : `#7aa2f7`
- Violet : `#bb9af7`
- Vert : `#9ece6a`
- Jaune : `#e0af68`
- Rouge : `#f7768e`
- Cyan : `#7dcfff`
- Gris (commentaires) : `#565f89`
- Fond : `#1a1b26`
- Texte : `#c0caf5`

## Bootstrap (nouvelle machine)

```bash
curl -fsSL https://raw.githubusercontent.com/gurvanlm/chezmoi/main/bootstrap.sh | bash
```

Installe chezmoi, clone le repo, et applique toute la config. Après : `source ~/.zshrc` puis `tools-update --check`.

## Editing Guidelines

- When editing `.tmpl` files, use Go's `text/template` syntax. Access machine-specific data via `{{ .chezmoi.os }}`, `{{ .chezmoi.hostname }}`, etc.
- Never put secrets directly in files — use `chezmoi secret` or template variables from a config file.
- After making changes, use `chezmoi diff` to verify before `chezmoi apply`.
