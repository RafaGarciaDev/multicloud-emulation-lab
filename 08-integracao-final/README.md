# Etapa 8 — Integração Final

## Objetivo

Amarrar todas as etapas anteriores num fluxo único, gerar o material final do portfólio (relatório consolidado) e validar o ciclo **subir → semear → integrar → sustentar** de ponta a ponta.

## Rodando o ciclo completo

```powershell
cd ..
./scripts/Start-Lab.ps1 -Stages all
./scripts/Test-Lab.ps1 -Stage all
```

## Checklist de encerramento por etapa (repita para 01-07)

- [ ] Serviço no ar e evidenciado (log/print/health check)
- [ ] Testes Pester da etapa passando
- [ ] Write-up da etapa preenchido
- [ ] Commit + squash-merge + tag no git (ver [Etapa 9](../GIT_WORKFLOW.md))
- [ ] Screenshot salvo em `docs/evidencias/` (crie essa pasta) pro README principal

## Relatório consolidado (opcional, mas recomendado)

Depois de rodar as 7 etapas técnicas, monte um único documento (Markdown ou PDF) com:
1. Sumário executivo (o que foi construído e por quê)
2. Arquitetura (diagrama do README principal)
3. Um write-up por etapa (evidência, limitação, conceito demonstrado)
4. Lições aprendidas (as que você já documentou em cada etapa)
5. Link do repositório

Esse é o documento que você anexa no LinkedIn/currículo, não o repositório cru.

## Próximo passo

Volte ao índice e siga para o post de LinkedIn (`../LINKEDIN_POST.md`).

⬅️ [Anterior: Diferenciação / IaC](../07-diferenciacao-iac/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Git & CI](../GIT_WORKFLOW.md)

---
