#!/usr/bin/env bash
# cursor-wsl.sh — bridge Git Bash (Windows) → cursor-agent no WSL.
# Assinatura identica ao cursor-agent nativo, p/ plugar em CURSOR=...
#   CURSOR=/path/to/cursor-wsl.sh ./claude-loop.sh "..."
#
# Prompt em arquivo sob $HOME ( /c/Users/... → /mnt/c/... ). Nunca use /tmp do
# Git Bash: ele NAO e o /tmp do WSL. CURSOR_WSL_DISTRO=Ubuntu (default).
# CURSOR_API_KEY precisa existir no WSL.
set -euo pipefail

DISTRO="${CURSOR_WSL_DISTRO:-Ubuntu}"

# Git Bash path (/c/Users/...) → WSL (/mnt/c/Users/...)
to_wsl() {
  local p="$1"
  if [[ "$p" =~ ^/([a-zA-Z])/(.*)$ ]]; then
    local drive="${BASH_REMATCH[1],,}"
    echo "/mnt/${drive}/${BASH_REMATCH[2]}"
  else
    echo "erro: path nao mapeavel p/ WSL (precisa /c/...): $p" >&2
    return 1
  fi
}

if [ "$#" -lt 1 ]; then
  echo "uso: $0 [flags...] <prompt>" >&2
  exit 2
fi

PROMPT="${!#}"
FLAGS=("${@:1:$#-1}")

# Temp SEMPRE sob $HOME estilo /c/... (visivel no WSL via /mnt/c/...)
if [[ "${HOME:-}" =~ ^/[a-zA-Z]/ ]]; then
  TMP_ROOT="${HOME}/AppData/Local/Temp"
else
  echo "erro: HOME nao e path Git Bash (/c/...): '${HOME:-}'" >&2
  exit 2
fi
mkdir -p "$TMP_ROOT"
PF="${TMP_ROOT}/cursor-wsl-prompt-$$.txt"
printf '%s' "$PROMPT" > "$PF"

WSL_PF=$(to_wsl "$PF")
WSL_CWD=$(to_wsl "$(pwd)")

qflags=""
for f in "${FLAGS[@]}"; do
  qflags+=" $(printf '%q' "$f")"
done

set +e
wsl.exe -d "$DISTRO" -- bash -lc \
  "cd $(printf %q "$WSL_CWD") && cursor-agent$qflags \"\$(cat $(printf %q "$WSL_PF"))\"; ec=\$?; rm -f $(printf %q "$WSL_PF"); exit \$ec"
ec=$?
set -e
rm -f "$PF"
exit "$ec"
