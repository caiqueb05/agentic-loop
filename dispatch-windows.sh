#!/usr/bin/env bash
# dispatch-windows.sh — agentic-loop AFK no Windows com failover Claude→Cursor.
#
# Uso (Git Bash), a partir do repo Spec Kit:
#   /c/Users/caique.bezerra/Downloads/agentic-loop-fork/dispatch-windows.sh
#   MAX_ITERS=20 /c/.../dispatch-windows.sh
#   EXECUTOR=cursor MAX_ITERS=1 /c/.../dispatch-windows.sh   # forca Cursor
#
# Continuity: estado so em disco (tasks.md [X], commits, arquivos). Quando o
# Claude estoura o limite, a proxima iteracao usa cursor-wsl.sh com o MESMO
# prompt — o Cursor le tasks.md e pega a proxima tarefa nao marcada.
set -euo pipefail

FORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="${REPO:-$(pwd)}"

# Bridge Windows → WSL (cursor-agent nativo). Override com CURSOR=... se quiser.
if [ -z "${CURSOR:-}" ]; then
  if [ -x "$HOME/bin/cursor-wsl.sh" ]; then
    CURSOR="$HOME/bin/cursor-wsl.sh"
  else
    CURSOR="$FORK_DIR/cursor/cursor-wsl.sh"
  fi
fi
export CURSOR
chmod +x "$CURSOR" 2>/dev/null || true

export CURSOR_FALLBACK="${CURSOR_FALLBACK:-auto}"
export CURSOR_MODEL="${CURSOR_MODEL:-auto}"
export EXECUTOR="${EXECUTOR:-auto}"
export MODEL="${MODEL:-claude-sonnet-5}"
export EFFORT="${EFFORT:-high}"
export MAX_ITERS="${MAX_ITERS:-30}"
export STUCK_LOG="${STUCK_LOG:-$REPO/.specify/agentic-loop.log}"
export STUCK_LIMIT="${STUCK_LIMIT:-2}"
export LOGDIR="${LOGDIR:-$HOME/Downloads/agentic-loop-logs}"
mkdir -p "$LOGDIR"

# Para quando so restarem tasks [MANUAL] (ou nenhuma unchecked)
if [ -z "${DONE_CHECK:-}" ]; then
  export DONE_CHECK="bash \"$FORK_DIR/examples/done-check-nonmanual.sh\" \"$REPO\""
fi

PROMPT_FILE="${PROMPT_FILE:-$FORK_DIR/prompts/grind-failover.md}"
if [ ! -f "$PROMPT_FILE" ]; then
  PROMPT_FILE="$FORK_DIR/prompts/grind-canonical.md"
fi

cd "$REPO"
echo ">> dispatch-windows: REPO=$REPO"
echo ">> CURSOR=$CURSOR FALLBACK=$CURSOR_FALLBACK EXECUTOR=$EXECUTOR MODEL=$MODEL"
echo ">> LOGDIR=$LOGDIR PROMPT_FILE=$PROMPT_FILE"

# sanity: cursor path
if [ "$CURSOR_FALLBACK" != off ] && ! { [ -x "$CURSOR" ] || command -v "$CURSOR" >/dev/null 2>&1; }; then
  echo "aviso: CURSOR nao executavel ($CURSOR) — failover desligado nesta sessao" >&2
  export CURSOR_FALLBACK=off
fi

exec env PROMPT_FILE="$PROMPT_FILE" "$FORK_DIR/claude-loop.sh"
