#!/bin/bash

sketchybar --add item front_app left \
  --set front_app padding_left=8 \
  icon.font="sketchybar-app-font:Regular:14.0" \
  icon.color=$FG \
  label.color=$FG \
  script="$PLUGIN_DIR/front_app.sh" \
  --subscribe front_app front_app_switched
