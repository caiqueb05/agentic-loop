#!/usr/bin/env bash
# Self-test da logica de failover/failback Claude<->Cursor (sem chamar API).
# Roda: bash test-failover.sh
set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Carrega so as funcoes (nao roda o loop). Prompt vai como $1 do source.
CLAUDE_LOOP_LIB=1 source "$SCRIPT_DIR/claude-loop.sh" x

fail=0
ok()   { echo "  ok: $1"; }
bad()  { echo "  FALHOU: $1" >&2; fail=1; }
eq()   { [ "$1" = "$2" ] && ok "$3" || bad "$3 (esperado '$2', veio '$1')"; }

now=$(date +%s)
future=$(( now + 600 ))
past=$(( now - 600 ))

# 1) Com Cursor disponivel e Claude bloqueado -> cursor
cursor_ok() { return 0; }
eq "$(choose_executor "$future" "$now")" "cursor" "Claude bloqueado + Cursor ok -> cursor"

# 2) Claude ja resetou (epoch no passado) -> claude (failback)
eq "$(choose_executor "$past" "$now")" "claude" "Claude resetou -> failback pro claude"

# 3) Sem Cursor (fallback off) -> sempre claude, mesmo bloqueado
cursor_ok() { return 1; }
eq "$(choose_executor "$future" "$now")" "claude" "sem Cursor -> claude mesmo bloqueado"

# 4) claude_reset_epoch parseia "resets 3:00pm" -> epoch futuro
RAWLOG="$(mktemp)"; echo "You've hit your limit · resets 3:00pm" > "$RAWLOG"
re=$(claude_reset_epoch)
[ "$re" -gt "$now" ] && ok "claude_reset_epoch parseou horario -> futuro" || bad "claude_reset_epoch nao parseou (veio '$re')"

# 5) Sem horario no log -> 0
echo "erro qualquer sem reset" > "$RAWLOG"
eq "$(claude_reset_epoch)" "0" "claude_reset_epoch sem horario -> 0"
rm -f "$RAWLOG"

# 6) rate_limited detecta a mensagem do Claude
RAWLOG="$(mktemp)"; echo "You've hit your limit · resets 3:00pm" > "$RAWLOG"
rate_limited && ok "rate_limited detecta limite do Claude" || bad "rate_limited nao detectou"
rm -f "$RAWLOG"

# 7) EXECUTOR=cursor forca cursor mesmo sem bloqueio
EXECUTOR=cursor
cursor_ok() { return 0; }
eq "$(choose_executor "$past" "$now")" "cursor" "EXECUTOR=cursor forca cursor"

# 8) EXECUTOR=claude forca claude mesmo bloqueado + Cursor ok
EXECUTOR=claude
cursor_ok() { return 0; }
eq "$(choose_executor "$future" "$now")" "claude" "EXECUTOR=claude forca claude"
EXECUTOR=auto

# 9) cursor_ok aceita path absoluto executavel
EXECUTOR=auto
CURSOR_FALLBACK=auto
fake_bin="$(mktemp)"
chmod +x "$fake_bin"
CURSOR="$fake_bin"
cursor_ok && ok "cursor_ok com path absoluto -x" || bad "cursor_ok rejeitou path absoluto"
rm -f "$fake_bin"
CURSOR=cursor-agent

[ "$fail" -eq 0 ] && echo "TODOS OS TESTES PASSARAM" || { echo "HOUVE FALHAS"; exit 1; }
