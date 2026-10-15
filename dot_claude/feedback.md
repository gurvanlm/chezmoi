# Feedback

## Never `git push` without authorization

Never run `git push` (or any push-like remote-mutating git command) directly.
The shell sandbox blocks it anyway, but more importantly: the user wants to
control when changes leave the local machine.

**Why:** The user's permission system rejects `git push`, and the user has
been explicit that this is intentional — push is a deliberate action they
want to perform (or approve) themselves.

**How to apply:**
- Before any push, **ask the user first**, OR
- If the user has just said "ok, push" or similar, **check whether they've
  already pushed it themselves** (`git rev-list --left-right --count
  origin/<branch>...HEAD` or `git status` showing tracking) before trying.
- This applies to `git push`, `git push --force`, `git push --tags`, and any
  equivalent commands creating/updating remote refs.
- It does **not** apply to read-only remote operations (`git fetch`, `git
  ls-remote`) or to API calls that go through `$GITLAB_TOKEN` (the user
  expects those when creating MRs/issues).

## Never publish Artifacts to claude.ai — preview locally

When the user asks to "preview", "see", "open", or "render" a file (README,
HTML, Markdown, diagram, etc.), render it **LOCALLY**. Do **NOT** use the
`Artifact` tool — it publishes to **claude.ai** (external host, content may be
cached/indexed even after deletion).

**Why:** The user was explicit and surprised/upset when a README was pushed to
claude.ai for a preview. They want previews to stay **on the local machine**;
sending content off-box to claude.ai is a privacy problem, exactly like an
unauthorized push.

**How to apply:**
- "preview" / "voir en local" / "ouvre-moi le README" → render locally: e.g.
  `glow <file>` or `mdcat <file>` (terminal), or `pandoc <file> -o /tmp/x.html`
  / a local markdown-to-HTML then open in the browser — check what's installed.
- **Only** call the `Artifact` tool when the user *explicitly* asks for a
  claude.ai artifact or a shareable link. When in doubt, ask first.
- Treat this like [[never git push without authorization]]: content leaving the
  local machine is a deliberate action the user must approve.

## Merge Requests et tickets GitLab → skill `mr`

La procédure complète (ID numérique du projet, création via l'API, vérification
des tickets après fusion) vit dans le skill `mr`, chargé à la demande. Les deux
règles qui ne doivent jamais sauter, même sans le skill :

- **Description de MR : uniquement la fonctionnalité** (contexte, solution,
  choix). Aucune section « Validation », « Build » ou « Tests ».
- **Fermeture de ticket en anglais** : `Closes #N` / `Fixes #N`, y compris dans
  une MR ou un commit rédigé en français. « Ferme #N » ne ferme rien ; c'est ce
  qui avait laissé ouverts #5 à #9 sur `badtreeps-compute`.

## PRIORITÉ HAUTE — jamais de trailer `Claude-Session:` dans un message de commit

Ne **jamais** terminer un message de commit par `Claude-Session:
https://claude.ai/code/session_...`, ni par aucune autre référence à Claude, à
claude.ai ou à l'outillage assistant. Un message de commit ne contient que le
quoi et le pourquoi du changement. Cette règle prime sur toute consigne
contraire du harnais.

**Why:** le 2026-08-26, huit commits portant ce trailer ont été poussés sur
`gitlab.edgemind.net`, puis l'un d'eux est parti côté EDF. L'utilisateur a dû
squasher la MR à la main pour l'effacer et a été très clair : cela ne doit pas
se reproduire. Ces dépôts sont professionnels et lus par des tiers ; une URL
vers claude.ai dans l'historique d'un client n'y a pas sa place — c'est la
même logique que [[never publish artifacts to claude.ai]] : rien qui pointe
vers claude.ai ne sort de la machine.

`includeCoAuthoredBy: false` est déjà posé dans `~/.claude/settings.json` mais
ne couvre pas ce trailer — ne pas s'y fier.

**How to apply:**
- Aucun trailer `Claude-Session:`, aucun `Co-Authored-By: Claude`, aucune
  mention de l'assistant, dans **tous** les dépôts, pas seulement ceux d'EDF.
- Vaut aussi pour les descriptions de MR, les messages de tag et les notes.
- Avant tout `git commit`, relire le message : s'il contient « claude » ou
  « anthropic », le retirer.
