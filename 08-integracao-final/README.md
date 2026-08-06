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

- [x] Serviço no ar e evidenciado (log/print/health check) — todas as etapas 01-07, ver write-up de cada uma
- [x] Testes Pester da etapa passando — suíte completa (`Test-Lab.ps1 -Stage all`): 25 passando, 4 falhando (limitação documentada do LocalCloud), 1 pulado
- [x] Write-up da etapa preenchido — 01, 02, 03, 05, 06, 07 preenchidos nesta sessão (2026-08-06); 04 já estava
- [x] Commit + tag no git (ver [Etapa 9](../GIT_WORKFLOW.md)) — 10 tags `v0.1` a `v1.0`, CI verde (3/3 jobs) desde 2026-08-06
- [ ] Screenshot salvo em `docs/evidencias/` pro README principal — diagrama de arquitetura adicionado; screenshots de dashboards ficam a critério de quem publica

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
