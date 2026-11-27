#!/bin/bash

sketchybar --add item aerospace left \
    --set aerospace background.color=$ITEM_BG_COLOR \
    icon.drawing=off \
    icon.padding_left=0 \
    icon.padding_right=0 \
    label.color=$WHITE \
    label.padding_left=8 \
    label.padding_right=8 \
    script="$PLUGIN_DIR/aerospace_active.sh" \
    click_script="aerospace workspace-back-and-forth" \
    --subscribe aerospace aerospace_workspace_change

