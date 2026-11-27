#!/bin/bash

if [ "$SENDER" = "front_app_switched" ]; then
  source "$CONFIG_DIR/plugins/app_icon.sh"
  app_icon "$INFO"
  # Apps without a glyph in sketchybar-app-font get no icon rather than a blank box.
  if [ "$icon_result" = ":default:" ]; then
    sketchybar --set "$NAME" label="$INFO" icon.drawing=off
  else
    sketchybar --set "$NAME" label="$INFO" icon="$icon_result" icon.drawing=on
  fi
fi
