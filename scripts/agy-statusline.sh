#!/bin/bash
# Antigravity CLI (agy) status line, modeled after ~/.claude/statusline.sh:
#   …/repo/dir ( branch)[!?]              <model> (󰧑 <effort>)
#   48k/1M 5% [#...................]       5h ▬▬▬▬▬ 7% 3h48m │ wk ▬▬▬▬▬ 22%
input=$(cat)

# Extract fields from agy's statusLine JSON payload.
IFS=$'\x1f' read -r dir model effort term_w mode size pct raw_pct cur_used total_in \
  rl5_pct rl5_sec rl7_pct < <(
  jq -r '
    (.model.display_name // .model.name // .model.id // "") as $model |
    (if ($model | test("gemini"; "i")) then "gemini" else "3p" end) as $prefix |
    (.quota // {}) as $q |
    ($q["\($prefix)-5h"] // $q["gemini-5h"] // $q["3p-5h"] // null) as $b5 |
    ($q["\($prefix)-weekly"] // $q["gemini-weekly"] // $q["3p-weekly"] // null) as $b7 |
    def used_pct(b):
      if (b != null and (b.remaining_fraction // null) != null) then
        ((1 - b.remaining_fraction) * 100 | round)
      elif (b != null and (b.used_percentage // null) != null) then
        (b.used_percentage | round)
      else "" end;
    (
      (.context_window.current_usage.input_tokens // 0) +
      (.context_window.current_usage.cache_creation_input_tokens // 0) +
      (.context_window.current_usage.cache_read_input_tokens // 0)
    ) as $cur |
    [
      (.workspace.current_dir // .cwd // ""),
      $model,
      (.model.effort // .effort.level // (if (.effort | type) == "string" then .effort else "" end)),
      (.terminal_width // ""),
      (.cycle_mode // ""),
      (.context_window.context_window_size // 0),
      (.context_window.used_percentage // "" | if . == "" then "" else round end),
      (.context_window.used_percentage // ""),
      $cur,
      (.context_window.total_input_tokens // 0),
      used_pct($b5),
      ($b5.reset_in_seconds // ""),
      used_pct($b7)
    ] | map(tostring) | join("\u001f")
  ' <<<"$input" 2>/dev/null
)

# agy embeds the effort in display_name (e.g. "Gemini 4 Neon (Medium)");
# strip it so it isn't duplicated next to "(󰧑 medium)".
if [[ $model =~ ^(.+)\ \((Minimal|Low|Medium|High|Max|minimal|low|medium|high|max)\)$ ]]; then
  model="${BASH_REMATCH[1]}"
  if [[ -z $effort ]]; then
    effort=$(printf '%s' "${BASH_REMATCH[2]}" | tr '[:upper:]' '[:lower:]')
  fi
fi

width=${term_w:-${COLUMNS:-$(tput cols 2>/dev/null || echo 80)}}
margin=2
cols=$((width - margin))

reset=$'\033[0m'; dim=$'\033[2m'
blue=$'\033[34m'; green=$'\033[32m'
rgb() { printf '\033[38;2;%s;%s;%sm' "$1" "$2" "$3"; }
muted=$'\033[2m'$(rgb 202 211 245)

# Pad between a left and right part so the right part ends at $cols.
# Leading U+2800 (braille blank) prevents leading-space trimming when left is empty.
row() { # left left_len right right_len
  local gap=$((cols - $2 - $4)); ((gap < 1)) && gap=1
  if [[ -z $1 ]]; then
    printf '\342\240\200%*s%s\n' $((gap - 1)) '' "$3"
  else
    printf '%s%*s%s\n' "$1" "$gap" '' "$3"
  fi
}

# 54050 -> 54k, 1000000 -> 1M, 1048576 -> 1M, 1500000 -> 1.5M
human() {
  local n=$1
  if ((n >= 1000000)); then
    local tenth=$((n % 1000000 / 100000))
    if ((tenth == 0)); then echo "$((n / 1000000))M"
    else printf '%d.%dM\n' $((n / 1000000)) "$tenth"; fi
  elif ((n >= 1000)); then echo "$((n / 1000))k"
  else echo "$n"; fi
}

# Line 1: Starship directory and git on the left, model and effort on the right.
folder=${dir##*/}
branch=""
if [[ -n $dir ]]; then
  branch=$(git --no-optional-locks -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null \
    || git --no-optional-locks -C "$dir" rev-parse --short HEAD 2>/dev/null)
fi

# Model and effort colours from the herdr-graphite theme (~/dotfiles/ghostty/themes):
# lavender (palette 13), teal (palette 6) and grey (palette 8) for the brackets.
model_c=$'\033[38;2;203;183;230m'; effort_c=$'\033[38;2;140;189;195m'; dot_c=$'\033[38;2;129;135;147m'
right=""; right_len=0
if [[ -n $mode ]]; then
  mode_label=${mode//_/ }
  mode_label=${mode_label//-/ }
  case "$mode" in
    auto)                   mode_c=$(rgb 166 218 149); mode_icon="▸▸ " ;;
    accept*edit*|edit*)     mode_c=$(rgb 203 183 230); mode_icon="▸▸ " ;;
    plan*)                  mode_c=$(rgb 138 173 244); mode_icon="║ "  ;;
    yolo*|bypass*|danger*)  mode_c=$(rgb 237 135 150); mode_icon="▸▸ " ;;
    *)                      mode_c=$muted;             mode_icon=""    ;;
  esac
  right+="${mode_c}${mode_icon}${mode_label}${reset}  "
  right_len=$((right_len + ${#mode_icon} + ${#mode_label} + 2))
fi
right+="${model_c}${model}${reset}"; right_len=$((right_len + ${#model}))
if [[ -n $effort ]]; then
  right+=" ${dot_c}(${effort_c}󰧑 ${effort}${dot_c})${reset}"
  right_len=$((right_len + 5 + ${#effort}))
fi

avail=$((cols - right_len - 1))

vislen() { # visible length of a string with colour codes
  local plain z; plain=$(printf '%s' "$1" | sed $'s/\x1b\\[[0-9;]*m//g')
  for z in $'\342\200\213' $'\342\200\214' $'\342\200\215' $'\342\201\240' \
    $'\357\273\277' $'\357\270\217'; do
    plain=${plain//"$z"/}
  done
  echo ${#plain}
}

left=""; left_len=0
if [[ -n $dir ]] && command -v starship >/dev/null; then
  left=$(cd "$dir" 2>/dev/null && export STARSHIP_SHELL= &&
    printf '%s%s%s' "$(starship module directory)" "$(starship module git_branch)" \
      "$(starship module git_status)")
  left=${left%"${left##*[! ]}"}
  left_len=$(vislen "$left")
fi

if [[ -z $left ]] || ((left_len > avail)); then
  fit() { # text max -> text cut to max chars with a trailing …
    if ((${#1} <= $2)); then echo "$1"
    elif (($2 <= 1)); then echo ""
    else echo "${1:0:$(($2 - 1))}…"; fi
  }
  sep=0; [[ -n $branch ]] && sep=2
  over=$((${#folder} + sep + ${#branch} - avail))
  if ((over > 0)); then
    keep=$((${#folder} - over)); ((keep < 8)) && keep=8
    folder=$(fit "$folder" "$keep")
    branch=$(fit "$branch" $((avail - ${#folder} - sep)))
  fi
  left="${blue}${folder}${reset}"; left_len=${#folder}
  if [[ -n $branch ]]; then
    left+="  ${green}${branch}${reset}"; left_len=$((left_len + 2 + ${#branch}))
  fi
fi
row "$left" "$left_len" "$right" "$right_len"

# Line 2: context on the left, usage/quota limits on the right.
ctx_c=$(rgb 138 173 244); limit_c=$(rgb 166 218 149)

bar_of() { # pct low_colour bar_width [full empty] -> sets c (level colour) and bar
  local p=$1 bar_w=$3 full=${4:-▬} empty=${5:-▬} filled i
  if ((p >= 80)); then c=$(rgb 237 135 150)        # red
  elif ((p >= 50)); then c=$(rgb 238 212 159)      # yellow
  else c=$2; fi
  filled=$(((p * bar_w + 50) / 100)); ((filled > bar_w)) && filled=$bar_w
  bar="$c"; for ((i = 0; i < filled; i++)); do bar+=$full; done
  bar+="$reset$c$dim"; for ((i = filled; i < bar_w; i++)); do bar+=$empty; done
  bar+=$reset
}

meter() { # label pct detail low_colour bar_width -> sets meter_out and meter_len
  local label=$1 p=$2 detail=$3 bar_w=$5 c bar
  bar_of "$p" "$4" "$bar_w"
  meter_out="${muted}${label}${reset} ${bar}${reset} ${c}${p}%${reset}"
  meter_len=$((${#label} + 1 + bar_w + 1 + ${#p} + 1))
  if [[ -n $detail ]]; then
    meter_out+=" ${muted}${detail}${reset}"; meter_len=$((meter_len + 1 + ${#detail}))
  fi
}

fmt_duration() { # seconds -> "42m", "16h43m" or "2d4h"
  local s=${1%.*}
  [[ -z $s ]] && return
  ((s <= 0)) && return
  if ((s >= 86400)); then echo "$((s / 86400))d$((s % 86400 / 3600))h"
  elif ((s >= 3600)); then echo "$((s / 3600))h$((s % 3600 / 60))m"
  else echo "$(((s + 59) / 60))m"; fi
}

sep_c=$(rgb 69 72 79)
limits=""; limits_len=0
rl5_detail=""
if [[ -n $rl5_sec ]]; then
  rl5_detail=$(fmt_duration "$rl5_sec")
fi

if [[ -n $rl5_pct ]]; then
  meter "5h" "$rl5_pct" "$rl5_detail" "$limit_c" 5
  limits+=$meter_out; limits_len=$((limits_len + meter_len))
fi
if [[ -n $rl7_pct ]]; then
  meter "wk" "$rl7_pct" "" "$limit_c" 5
  if ((limits_len > 0)); then limits+="${sep_c} │ ${reset}"; limits_len=$((limits_len + 3)); fi
  limits+=$meter_out; limits_len=$((limits_len + meter_len))
fi

ctx=""; ctx_len=0
if ((size > 0)) && [[ -n $pct ]]; then
  if ((cur_used > 0)); then
    used=$cur_used
  elif [[ -n $raw_pct ]]; then
    used=$(awk -v p="$raw_pct" -v s="$size" 'BEGIN { printf "%.0f", (p * s) / 100 }')
  else
    used=$total_in
  fi
  tokens="$(human "$used")/$(human "$size")"
  bar_of "$pct" "$ctx_c" 20 "#" "."
  pct_c=$c
  bar=${bar//"$c"/$(rgb 255 255 255)}
  ctx="${muted}${tokens}${reset} ${pct_c}${pct}%${reset} ${muted}[${reset}${bar}${muted}]${reset}"
  ctx_len=$((${#tokens} + 1 + ${#pct} + 1 + 1 + 1 + 20 + 1))
fi

if ((limits_len > 0)) && ((ctx_len == 0 || ctx_len + 1 + limits_len <= cols)); then
  row "$ctx" "$ctx_len" "$limits" "$limits_len"
elif ((ctx_len > 0)); then
  printf '%s\n' "$ctx"
fi
