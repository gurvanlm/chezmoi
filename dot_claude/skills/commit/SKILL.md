---
name: commit
description: Prépare et crée un ou plusieurs commits git à partir des modifications en cours. À utiliser dès que l'utilisateur demande de commiter, de « préparer un commit » ou de découper des changements en commits.
argument-hint: "[consigne optionnelle, ex. « un commit par sujet »]"
---
# Préparer un commit

1. **Inspecter** : `git status`, `git diff` et `git diff --staged`, puis
   `git log --oneline -10` pour reprendre la convention du dépôt (préfixe
   `scope:`, langue, longueur).
2. **Découper** : un commit par sujet cohérent. Si les changements mélangent
   plusieurs sujets, proposer le découpage avant de commiter et indexer
   fichier par fichier (`git add <chemin>`, jamais `git add -A` à l'aveugle).
   Ne jamais indexer de secrets (`.env`, tokens, credentials).
3. **Rédiger** le message :
   - court : une ligne de résumé, le corps seulement si le *pourquoi* n'est
     pas évident ;
   - dans la langue et le style des commits existants ;
   - **aucune attribution** : pas de `Co-Authored-By`, pas de
     `Claude-Session:`, aucune mention de l'assistant, de claude.ai ou
     d'Anthropic ;
   - pour fermer un ticket GitLab : `Closes #N` / `Fixes #N` en **anglais**,
     même dans un message en français (« Ferme #N » ne ferme rien).
4. **Commiter** puis afficher `git log --oneline -<n>` pour confirmer.

Ne **jamais** pousser : `git push` reste une action de l'utilisateur. Si
l'utilisateur a dit « attends, je veux tester avant », s'arrêter après la
proposition de message sans commiter.
