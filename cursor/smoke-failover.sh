#!/usr/bin/env bash
set -euo pipefail
FORK=/c/Users/caique.bezerra/Downloads/agentic-loop-fork
export CURSOR="$HOME/bin/cursor-wsl.sh"
export CURSOR_FALLBACK=auto
chmod +x "$CURSOR"

# unit: cursor_ok + choose_executor
CLAUDE_LOOP_LIB=1 source "$FORK/claude-loop.sh" x
cursor_ok && echo CURSOR_OK=yes || { echo CURSOR_OK=no; exit 1; }
now=$(date +%s)
future=$((now + 600))
ex=$(choose_executor "$future" "$now")
echo "choose_executor_blocked=$ex"
[ "$ex" = cursor ] || { echo FAIL expected cursor; exit 1; }

# smoke EXECUTOR=cursor
TMP="$HOME/AppData/Local/Temp/cursor-failover-smoke-$$"
mkdir -p "$TMP" && cd "$TMP"
git init -q
git config user.email t@t.local
git config user.name t
echo hi > README.md
git add README.md && git commit -q -m init
export EXECUTOR=cursor
export MAX_ITERS=1
export LOGDIR="$TMP/logs"
mkdir -p "$LOGDIR"
unset DONE_CHECK
"$FORK/claude-loop.sh" "Create file ping.txt containing exactly: failover-ok. Do nothing else."
if [ -f ping.txt ] && grep -q 'failover-ok' ping.txt; then
  echo SMOKE_PASS
else
  echo SMOKE_FAIL
  ls -la
  exit 1
fi
