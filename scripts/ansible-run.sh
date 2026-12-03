#!/usr/bin/env bash
set -euo pipefail

# Convenience wrapper for running our Ansible playbook with sane defaults.
# - Uses uvx to run a modern ansible-core (no system Python conflicts)
# - Points to repo's ansible.cfg and inventory automatically
# - Supports local runs (auto-elevating when needed) and remote hosts via --limit

need() { command -v "$1" >/dev/null 2>&1; }
log()  { printf "\033[1;34m>>\033[0m %s\n" "$*"; }
err()  { printf "\033[1;31m!!\033[0m %s\n" "$*" >&2; }

usage() {
  cat <<'EOF'
Usage: scripts/ansible-run.sh [--limit <host>] [--user <name>] [--tags <t1,t2>] [--skip-tags <t3,t4>] [--] [extra ansible args]

Examples:
  scripts/ansible-run.sh --user aiman --tags packages,mise -vv
  scripts/ansible-run.sh --limit dellxps --tags mise
  scripts/ansible-run.sh --user aiman --tags links

Notes:
  - Runs ansible/playbook.yml with inventory ansible/inventory.ini (default limit: local)
  - Uses uvx (https://astral.sh/uv). If uvx is not found, run scripts/bootstrap-server.sh or `mise install`
EOF
}

LIMIT="local"
TARGET_USER="${SUDO_USER:-${USER:-aiman}}"
TAGS=""
SKIP_TAGS=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --limit|-l)
      if [[ $# -lt 2 ]]; then err "--limit requires a value"; usage; exit 2; fi
      LIMIT="$2"; shift 2 ;;
    --user|-u)
      if [[ $# -lt 2 ]]; then err "--user requires a value"; usage; exit 2; fi
      TARGET_USER="$2"; shift 2 ;;
    --tags)
      if [[ $# -lt 2 ]]; then err "--tags requires a value"; usage; exit 2; fi
      TAGS="$2"; shift 2 ;;
    --skip-tags)
      if [[ $# -lt 2 ]]; then err "--skip-tags requires a value"; usage; exit 2; fi
      SKIP_TAGS="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    *) break ;;
  esac
done

# Ensure uvx exists (check mise shims and ~/.local/bin, including original user after sudo)
if ! need uvx; then
  extra_paths=(
    "$HOME/.local/share/mise/shims"
    "$HOME/.local/bin"
  )
  if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
    sudo_home="$(eval echo "~${SUDO_USER}")"
    extra_paths+=(
      "$sudo_home/.local/share/mise/shims"
      "$sudo_home/.local/bin"
    )
  fi
  for p in "${extra_paths[@]}"; do
    [[ -d "$p" ]] && export PATH="$p:$PATH"
  done
fi
if ! need uvx; then
  err "uvx not found. Run scripts/bootstrap-server.sh (as root), or install uv via mise / https://astral.sh/uv"
  exit 1
fi

# Ensure we run from repo root
cd "$(dirname "${BASH_SOURCE[0]}")/.."

export ANSIBLE_CONFIG=ansible/ansible.cfg
export ANSIBLE_INVENTORY=ansible/inventory.ini

# Elevate to root automatically only for local runs that include sudo/full tasks
NEED_ROOT=0
if [[ "$LIMIT" == "local" && ( -z "$TAGS" || ",${TAGS}," == *",sudo,"* ) ]]; then
  NEED_ROOT=1
fi
if [[ $NEED_ROOT -eq 1 && $EUID -ne 0 && -z "${ANSIBLE_RUN_ELEVATED:-}" ]]; then
  if need sudo; then
    log "Elevating to root for local privileged tasks"
    export ANSIBLE_RUN_ELEVATED=1
    reexec_args=(--limit "$LIMIT" --user "$TARGET_USER")
    [[ -n "$TAGS" ]] && reexec_args+=(--tags "$TAGS")
    [[ -n "$SKIP_TAGS" ]] && reexec_args+=(--skip-tags "$SKIP_TAGS")
    exec sudo -E "${BASH_SOURCE[0]}" "${reexec_args[@]}" -- "$@"
  else
    err "sudo not available. Run this script as root for initial sudo setup."
    exit 1
  fi
fi

cmd=(uvx --from ansible-core ansible-playbook -i ansible/inventory.ini ansible/playbook.yml -l "$LIMIT" -e "user=${TARGET_USER}" -e ansible_python_interpreter=/usr/bin/python3)

[[ -n "$TAGS" ]] && cmd+=(--tags "$TAGS")
[[ -n "$SKIP_TAGS" ]] && cmd+=(--skip-tags "$SKIP_TAGS")

# Pass through any remaining args directly to ansible-playbook
if [[ $# -gt 0 ]]; then
  cmd+=("$@")
fi

log "Running: ${cmd[*]}"
# Enable trace if ANSIBLE_RUN_DEBUG=1
if [[ "${ANSIBLE_RUN_DEBUG:-0}" == "1" ]]; then set -x; fi
exec "${cmd[@]}"
