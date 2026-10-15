---
name: mr
description: Crée ou met à jour une Merge Request sur gitlab.edgemind.net via l'API REST, et vérifie la fermeture des tickets après fusion. À utiliser dès que l'utilisateur parle de MR, de merge request ou de fermer un ticket GitLab.
argument-hint: "[branche cible] [#ticket]"
---
# Merge Request GitLab (gitlab.edgemind.net)

`glab` n'est pas installé : passer par `curl` et l'en-tête
`PRIVATE-TOKEN: $GITLAB_TOKEN`. Ne jamais afficher la valeur du token.

## 1. Identifier le projet par son ID numérique

**Toujours** l'ID numérique, jamais le chemin encodé `group%2Fprojet` :

```bash
curl -sS --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
     "https://gitlab.edgemind.net/api/v4/projects?search=<nom>" | jq '.[] | {id, path_with_namespace}'
```

IDs connus : `badtreeps-compute` = 4, `badtreeps-application` = 5.

## 2. Vérifier que la branche est poussée

`git rev-list --left-right --count origin/<branche>...HEAD`. Si la branche
n'est pas sur le remote ou a des commits en avance, **demander à
l'utilisateur de pousser** : ne jamais lancer `git push` soi-même.

## 3. Rédiger la description

En français, et seulement sur la **fonctionnalité** : contexte, solution, choix
de conception. **Pas** de section « Validation », « Build » ou « Tests », et
aucune mention de compilation ou de tests passés en local.

Ligne de fermeture en **anglais**, même si tout le reste est en français :
`Closes #N` (ou `Fixes #N`, `Resolves #N`). « Ferme #N » ne ferme rien.

Aucune référence à l'assistant, à claude.ai ou à Anthropic.

## 4. Créer la MR

```bash
curl -sS --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
     --data-urlencode "source_branch=<branche>" \
     --data-urlencode "target_branch=<cible>" \
     --data-urlencode "title=<titre>" \
     --data-urlencode "description=<corps markdown>" \
     "https://gitlab.edgemind.net/api/v4/projects/<ID>/merge_requests" | jq '{iid, web_url}'
```

Donner l'URL `web_url` à l'utilisateur.

## 5. Après la fusion : vérifier les tickets

```bash
curl -sS --header "PRIVATE-TOKEN: $GITLAB_TOKEN" \
     "https://gitlab.edgemind.net/api/v4/projects/<ID>/issues/<N>" | jq -r .state
```

Si le ticket est encore `opened` : publier d'abord une note qui pointe la MR et
le commit de fusion (`POST .../issues/<N>/notes`), puis le fermer
(`PUT .../issues/<N>` avec `state_event=close`).
