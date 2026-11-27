#!/bin/bash

# Graphite — matches Herdr's default dark theme (sampled from its window).

# Sketchybar renders colours slightly lighter than given: 0xff101114 shows
# on screen as #14151a, Herdr's sidebar / tab bar (measured).
export BAR_COLOR=0xff101114
export PILL_COLOR=0xff232529      # groups (workspaces, status)
export HIGHLIGHT_COLOR=0xff3b82f6 # focused workspace: Herdr's blue accent

export FG=0xffe8e9eb       # primary text
export FG_MUTED=0xffa9adb3 # secondary text (date)
export FG_DIM=0xff5f6368   # empty workspaces

export ACCENT_COLOR=0xff3b82f6 # Herdr's blue accent
export GREEN=0xff4ade80
export YELLOW=0xfffacc15
export ORANGE=0xfffb923c
export RED=0xfff87171
