#!/bin/bash

sketchybar --add item volume right \
  --set volume padding_left=6 \
  icon.color=$ACCENT_COLOR \
  icon.width=20 \
  script="$PLUGIN_DIR/volume.sh" \
  --subscribe volume volume_change
