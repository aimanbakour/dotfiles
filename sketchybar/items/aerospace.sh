#!/bin/bash

# One item per AeroSpace workspace (all always shown): the number as icon, its
# category glyph as label. plugins/aerospace.sh colours them.

WORKSPACES="$(aerospace list-workspaces --all 2>/dev/null)"
if [ -z "$WORKSPACES" ]; then
  # CLI unavailable (e.g. AeroSpace not running yet): read names from its config.
  WORKSPACES="$(grep -v '^[[:space:]]*#' "$HOME/.config/aerospace/aerospace.toml" | grep -oE "workspace [A-Za-z0-9]+'" |
    sed -E "s/workspace (.*)'/\1/" | LC_ALL=C sort -u)"
fi

# Category icon per workspace. Most are Symbols Nerd Font glyphs; ":name:"
# values are sketchybar-app-font glyphs. Keep in sync with aerospace.toml.
NERD_FONT="Symbols Nerd Font:Regular:14.0"
APP_FONT="sketchybar-app-font:Regular:15.0"
category_icon() {
  case "$1" in
    1) echo "󰖟" ;;          # Browser (md-web)
    2) echo ":iterm:" ;;    # Code (app font)
    3) echo "󰀵" ;;          # Apple (md-apple)
    4) echo "󰈙" ;;          # Documents (md-file_document)
    5) echo "󰕰" ;;          # Misc (md-view_grid)
    *) echo "" ;;
  esac
}

for ws in $WORKSPACES; do
  glyph="$(category_icon "$ws")"
  case "$glyph" in :*:) font="$APP_FONT" ;; *) font="$NERD_FONT" ;; esac
  sketchybar --add item "ws.$ws" left \
    --set "ws.$ws" \
    padding_left=1 \
    padding_right=1 \
    icon="$ws" \
    icon.font="SF Pro Rounded:Bold:13.0" \
    icon.color=$FG_DIM \
    icon.padding_left=8 \
    icon.padding_right=4 \
    label="$glyph" \
    label.font="$font" \
    label.color=$FG_DIM \
    label.padding_left=0 \
    label.padding_right=8 \
    background.color=$HIGHLIGHT_COLOR \
    background.height=18 \
    background.corner_radius=5 \
    click_script="aerospace workspace $ws"
done

sketchybar --add bracket workspaces '/ws\..*/' \
  --set workspaces background.drawing=on \
  background.color=$PILL_COLOR

# Invisible controller that refreshes the workspace items.
sketchybar --add item aerospace left \
  --set aerospace drawing=off \
  updates=on \
  script="$PLUGIN_DIR/aerospace.sh $(echo $WORKSPACES)" \
  --subscribe aerospace aerospace_workspace_change front_app_switched system_woke
