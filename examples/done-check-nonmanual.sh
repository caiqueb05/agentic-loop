#!/usr/bin/env bash
# DONE_CHECK Spec Kit: 0 = pronto (sem - [ ] nao-[MANUAL] restante).
# Uso: DONE_CHECK='bash /path/to/done-check-nonmanual.sh' ./claude-loop.sh
set -euo pipefail
ROOT="${1:-.}"
TASKS=$(ls "$ROOT"/specs/*/tasks.md 2>/dev/null | head -1 || true)
[ -n "$TASKS" ] && [ -f "$TASKS" ] || { echo "sem tasks.md"; exit 0; }
# ha unchecked nao-manual? se sim, ainda nao acabou (exit 1)
if grep -E '^[[:space:]]*-[[:space:]]*\[[[:space:]]\]' "$TASKS" | grep -v '\[MANUAL\]' | grep -q .; then
  exit 1
fi
exit 0
