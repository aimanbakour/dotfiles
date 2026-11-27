#!/bin/bash

# Source this, then: app_icon "App Name"  → sets $icon_result (":name:" glyph).
# icon_map_fn.sh is upstream's icon_map.sh from kvndrsslr/sketchybar-app-font;
# update it together with the font. Local overrides go below.

source "$CONFIG_DIR/plugins/icon_map_fn.sh"

app_icon() {
  case "$1" in
    "Simulator" | "Device Hub") icon_result=":xcode:" ;;
    *) __icon_map "$1" ;;
  esac
}
