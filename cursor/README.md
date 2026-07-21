# Cursor path (não use o bash motor no IDE)

No **Cursor IDE**, o driver é a skill `/loop` + `/agentic-loop` (ou Automations).
`claude-loop.sh` com `--dangerously-skip-permissions` é só para **Claude Code** AFK.

## Failover Claude ↔ Cursor (Windows) — continuar de onde parou

Estado = disco (`tasks.md`, commits, arquivos). O loop passa o **mesmo prompt**
nas duas engines; quando o Claude estoura o limite, a próxima iteração chama
`cursor-wsl.sh` → `cursor-agent` no WSL, que lê `tasks.md` e pega a próxima
`- [ ]` (ver `prompts/grind-failover.md`).

```bash
# Na raiz do repo Spec Kit (Git Bash):
bash /c/Users/caique.bezerra/Downloads/agentic-loop-fork/dispatch-windows.sh

# Ou pelo atalho do toollab-bot:
bash .specify/dispatch-loop.sh

# Forçar Cursor (teste do path):
EXECUTOR=cursor MAX_ITERS=1 bash .specify/dispatch-loop.sh
```

Defaults do `dispatch-windows.sh`:
- `CURSOR=$HOME/bin/cursor-wsl.sh` (ou `fork/cursor/cursor-wsl.sh`)
- `CURSOR_FALLBACK=auto`
- `DONE_CHECK` ignora `[MANUAL]`
- prompt = `prompts/grind-failover.md` (bloco CONTINUIDADE)

`CURSOR_API_KEY` precisa existir no WSL (`echo $CURSOR_API_KEY`). Na VM Linux:
`CURSOR=cursor-agent` (sem wrapper).

## Instalacao rapida (Cursor IDE)

1. Copie `commands/agentic-loop.md` → skill Cursor se ainda nao houver.
2. Copie `examples/agentic-loop.config.json` →
   `~/.cursor/standards/agentic-loop.config.json` (e/ou `.specify/` no projeto).
3. No Cursor: `usage_guard: false`.

## Grind

Preferir `prompts/grind-failover.md` no AFK; `grind-canonical.md` no interativo.
