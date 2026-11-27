#!/bin/bash

source "$CONFIG_DIR/colors.sh"

BATT="$(pmset -g batt)"
PERCENTAGE="$(grep -Eo "[0-9]+%" <<<"$BATT" | cut -d% -f1)"
[ -z "$PERCENTAGE" ] && exit 0

case $PERCENTAGE in
  9[0-9] | 100) ICON="􀛨" COLOR=$GREEN ;;
  [6-8][0-9]) ICON="􀺸" COLOR=$GREEN ;;
  [3-5][0-9]) ICON="􀺶" COLOR=$YELLOW ;;
  [1-2][0-9]) ICON="􀛩" COLOR=$ORANGE ;;
  *) ICON="􀛪" COLOR=$RED ;;
esac

if grep -q "AC Power" <<<"$BATT"; then
  ICON="􀢋"
  COLOR=$GREEN
fi

sketchybar --set "$NAME" icon="$ICON" icon.color=$COLOR label="${PERCENTAGE}%"
