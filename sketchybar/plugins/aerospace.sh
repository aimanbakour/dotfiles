#!/bin/bash

# Args: every workspace name. Highlights the focused one, brightens occupied
# ones, dims empty ones.

source "$CONFIG_DIR/colors.sh"

FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"
# AeroSpace unreachable: keep the current state rather than hiding everything.
[ -z "$FOCUSED" ] && exit 0
OCCUPIED="$(aerospace list-workspaces --monitor all --empty no 2>/dev/null)"

args=()
for ws in "$@"; do
  if [ "$ws" = "$FOCUSED" ]; then
    args+=(--set "ws.$ws" background.drawing=on icon.color=$FG label.color=$FG)
  elif grep -qx "$ws" <<<"$OCCUPIED"; then
    args+=(--set "ws.$ws" background.drawing=off icon.color=$FG label.color=$FG_MUTED)
  else
    args+=(--set "ws.$ws" background.drawing=off icon.color=$FG_DIM label.color=$FG_DIM)
  fi
done

sketchybar "${args[@]}"
