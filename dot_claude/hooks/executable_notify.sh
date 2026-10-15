#!/usr/bin/env bash
# Notification bureau quand Claude Code attend l'utilisateur (permission à
# accorder, ou tâche finie et session inactive). Branché sur l'événement
# Notification avec le matcher permission_prompt|idle_prompt.
#
# POURQUOI PAS Stop : il se déclenche à chaque réponse, y compris quand on
# regarde l'écran — trop bruyant. idle_prompt couvre « c'est fini ».
#
# Sans notify-send (serveur, session SSH) : ne fait rien, en silence.
set -uo pipefail

command -v notify-send > /dev/null 2>&1 || exit 0

input=$(cat)
type=$(jq -r '.notification_type // empty' <<< "$input" 2> /dev/null)
message=$(jq -r '.message // "Claude Code attend une réponse"' <<< "$input" 2> /dev/null)
project=$(basename "$(jq -r '.cwd // empty' <<< "$input" 2> /dev/null)")

case "$type" in
    permission_prompt) title="Claude — permission demandée" urgency=critical ;;
    idle_prompt)       title="Claude — terminé" urgency=normal ;;
    *)                 title="Claude" urgency=normal ;;
esac
[ -n "$project" ] && title="$title · $project"

notify-send --app-name="Claude Code" --icon=utilities-terminal \
    --urgency="$urgency" "$title" "$message" 2> /dev/null || true
exit 0
