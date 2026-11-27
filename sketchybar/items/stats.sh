#!/bin/bash

# CPU, RAM and disk usage in one pill. plugins/stats.sh updates all three.
# Icons: Symbols Nerd Font (oct-cpu, fa-memory, fa-hard_drive).

STAT_ICON_FONT="Symbols Nerd Font:Regular:14.0"

# Gap between this pill and the volume/battery pill.
sketchybar --add item stats_gap right --set stats_gap width=6

sketchybar --add item disk right \
  --set disk icon="" \
  icon.font="$STAT_ICON_FONT" \
  icon.color=$FG_MUTED \
  padding_right=6 \
  click_script="open -a 'Disk Utility'" \
  --add item memory right \
  --set memory icon="" \
  icon.font="$STAT_ICON_FONT" \
  icon.color=$FG_MUTED \
  click_script="open -a 'Activity Monitor'" \
  --add item cpu right \
  --set cpu icon="" \
  icon.font="$STAT_ICON_FONT" \
  icon.color=$FG_MUTED \
  padding_left=6 \
  update_freq=5 \
  script="$PLUGIN_DIR/stats.sh" \
  click_script="open -a 'Activity Monitor'" \
  --subscribe cpu system_woke

sketchybar --add bracket stats cpu memory disk \
  --set stats background.drawing=on \
  background.color=$PILL_COLOR
