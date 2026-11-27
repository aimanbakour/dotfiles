#!/bin/bash

# Date (muted) and time (bright) in one pill at the right edge. The time has a
# fixed width so proportional digits don't make the pill jitter each minute.

sketchybar --add item clock right \
  --set clock update_freq=10 \
  padding_left=0 \
  padding_right=0 \
  icon.drawing=off \
  label.width=48 \
  label.align=right \
  label.padding_left=0 \
  label.padding_right=10 \
  script="$PLUGIN_DIR/calendar.sh" \
  --add item date right \
  --set date padding_left=0 \
  padding_right=0 \
  icon.drawing=off \
  label.color=$FG_MUTED \
  label.padding_left=10 \
  label.padding_right=6

sketchybar --add bracket datetime date clock \
  --set datetime background.drawing=on \
  background.color=$PILL_COLOR

# Gap between this pill and the volume/battery pill.
sketchybar --add item datetime_gap right --set datetime_gap width=6
