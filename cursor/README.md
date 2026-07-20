# Cursor path (não use o bash motor aqui)

No **Cursor IDE**, o driver é a skill `/loop` + `/agentic-loop` (ou Automations).
`claude-loop.sh` com `--dangerously-skip-permissions` é só para **Claude Code** AFK.

## Failover Claude ↔ Cursor (Windows)

No Windows o Claude CLI roda no Git Bash; o `cursor-agent` nativo fica no WSL.
O bridge é `cursor/cursor-wsl.sh`:

```bash
# Git Bash, no repo alvo:
export CURSOR="/c/Users/.../agentic-loop-fork/cursor/cursor-wsl.sh"
export CURSOR_FALLBACK=auto          # default: assume no limite do Claude
export CURSOR_API_KEY=...            # precisa existir tambem no WSL

# Testar o path do Cursor sem esperar o limite:
EXECUTOR=cursor MAX_ITERS=1 ./claude-loop.sh "crie hello.txt com: cursor-works"
```

`EXECUTOR=auto|claude|cursor` — `cursor` forca o failover (teste); `auto` só troca
quando o Claude estoura o limite. Na VM Linux os dois CLIs sao nativos: aponte
`CURSOR=cursor-agent` (sem wrapper).

## Instalacao rapida

1. Copie `commands/agentic-loop.md` e `commands/agentic-loop-intake.md` para
   skills Cursor (ex.: `~/.cursor/skills/agentic-loop/SKILL.md`) ou mantenha
   o espelho ja adaptado no seu `~/.cursor/skills/`.
2. Copie `examples/agentic-loop.config.json` →
   `~/.cursor/standards/agentic-loop.config.json` (e/ou `.specify/` no projeto).
3. No Cursor: `usage_guard: false` (nao ha widget de sessao 5h).
4. Knobs espelhados do motor bash:
   - `available_by` / `available_min` / `safety_margin_min` → reserva humana (so
     relevante se um driver externo consultar usage; no Cursor costuma ficar `null`)
   - `stuck_log` / `stuck_limit` → o worker ja escreve `.specify/agentic-loop.log`;
     o bash `STUCK_*` le o mesmo arquivo quando voce usa `claude-loop.sh`

## Grind

Siga `prompts/grind-canonical.md`.
