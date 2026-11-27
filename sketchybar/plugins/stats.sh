#!/bin/bash

# Updates the cpu, memory and disk items (run by the cpu item every 5s).

source "$CONFIG_DIR/colors.sh"

# Label colour by load: normal, high (>=80), critical (>=90).
level_color() {
  if [ "$1" -ge 90 ]; then echo "$RED"
  elif [ "$1" -ge 80 ]; then echo "$ORANGE"
  else echo "$FG"; fi
}

# CPU: sum of per-process %CPU over all cores.
CORES="$(sysctl -n hw.ncpu)"
CPU="$(ps -A -o %cpu= | awk -v c="$CORES" '{s+=$1} END {v=s/c; if (v>100) v=100; printf "%.0f", v}')"

# RAM: Activity Monitor's "Memory Used" = app (anonymous - purgeable) + wired + compressed.
TOTAL="$(sysctl -n hw.memsize)"
MEM="$(vm_stat | awk -v total="$TOTAL" '
  /page size of/            { page = $8 }
  /Anonymous pages/         { anon = $3 }
  /Pages purgeable/         { purg = $3 }
  /Pages wired down/        { wired = $4 }
  /occupied by compressor/  { comp = $5 }
  END { printf "%.0f", (anon - purg + wired + comp) * page / total * 100 }')"

# Disk: the data volume, where your files live.
DISK="$(df -k /System/Volumes/Data | awk 'NR==2 { sub("%", "", $5); print $5 }')"

sketchybar --set cpu label="$CPU%" label.color="$(level_color "$CPU")" \
  --set memory label="$MEM%" label.color="$(level_color "$MEM")" \
  --set disk label="$DISK%" label.color="$(level_color "$DISK")"
