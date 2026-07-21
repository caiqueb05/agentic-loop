# Prompt canônico do grind COM continuity para failover Claude→Cursor

Use este texto como corpo do prompt (Claude Code via `claude-loop.sh` /
`dispatch-windows.sh`, ou Cursor `cursor-agent` no failover). Uma invocação =
**no máximo uma** task.

```text
CONTINUIDADE (failover): O estado vive SÓ em disco — tasks.md ([X]/[ ]),
commits `[agentic-loop]`, arquivos do repo. Se você é o Cursor assumindo
depois do Claude bater o limite (ou vice-versa): NÃO recomece a feature.
Leia tasks.md da feature ativa (.specify/feature.json), pegue a PRIMEIRA
tarefa `- [ ]` que NÃO seja [MANUAL], e continue dali. Tasks já `[X]` estão
feitas — não refaça.

Execute o protocolo agentic-loop para a próxima task pendente:

1. Spec Kit — ler plan.md/spec.md da feature; implementar só o primeiro `- [ ] T\d+` não-[MANUAL].
2. TDD — teste que falha → mínimo que passa → verde. Sem suite ornamental.
3. Ponytail — YAGNI → reuse → stdlib → diff mínimo. Sem abstração especulativa.
4. claude-mem — 3 camadas só se houver contexto útil: search → timeline → get_observations.
5. graphify — só se o grafo existir E o match for ambíguo; `--budget` baixo.
6. Blind review — subagent fresco com task + git diff + spec/plan → PASS|FAIL.
   Se subagent indisponível: testes verdes + checklist pai; nunca pular review.
7. Commit local `[agentic-loop] {id}: {short}` se PASS. Sem push/PR. Sem main.

Pare ao concluir uma task (ou ao bloquear). Logue em `.specify/agentic-loop.log`
(uma linha: timestamp + Txxx PASS|FAIL|BLOCK + motivo curto).
```

## Drivers

| Ambiente | Como rodar |
|---|---|
| Claude Code (interativo) | `/loop /agentic-loop` |
| Claude Code AFK + failover Cursor (Windows) | `dispatch-windows.sh` no repo |
| Cursor IDE | skill `/agentic-loop` + `/loop` — **não** usar `claude-loop.sh` |
| Forçar só Cursor (teste) | `EXECUTOR=cursor MAX_ITERS=1 dispatch-windows.sh` |
