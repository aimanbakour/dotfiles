#!/usr/bin/env bash

# The FOCUSED_WORKSPACE is passed as an environment variable by aerospace
if [ "$SENDER" = "aerospace_workspace_change" ]; then
    # Use the FOCUSED_WORKSPACE variable passed by aerospace
    sketchybar --set aerospace label="$FOCUSED_WORKSPACE"
else
    # Initial load - get current workspace
    FOCUSED=$(aerospace list-workspaces --focused)
    sketchybar --set aerospace label="$FOCUSED"
fi