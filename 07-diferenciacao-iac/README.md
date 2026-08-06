# Etapa 7 — Diferenciação / IaC

## Objetivo

Ir além do básico com IaC testável, CI/CD e observabilidade — o que mais pesa em portfólios DevOps/Cloud.

## 1. Terraform + tflocal + Terratest

`tflocal` é um wrapper do Terraform que redireciona chamadas AWS para o LocalStack:
```powershell
pip install terraform-local
tflocal init
tflocal apply
```

Combine com o **Terraform Test Framework** (nativo, 1.6+) ou **Terratest** (Go) para validar a infraestrutura provisionada. Este lab usa **Checkov** (scan de segurança, ver `Invoke-TerraformValidation.ps1`) como camada shift-left.

> **Não implementado:** Conftest/OPA (policies customizadas, ex. "buckets devem começar com `app-`", "versioning obrigatório") ficou só como ideia de extensão — chegou a existir um `infra/policy/versioning.rego` órfão (nunca executado por nenhum script) que foi removido por não corresponder a nada de verdade. Se for implementar depois, adicionar `conftest test --policy infra/policy infra/plan.json` ao `Invoke-TerraformValidation.ps1` após o `tflocal apply`.

## 2. CI/CD com GitHub Actions

Ver workflow completo na [Etapa 9 — Git & CI](../GIT_WORKFLOW.md#githubworkflowstestlabyml).

## 3. Observabilidade

Prometheus + Grafana + cAdvisor para métricas de containers, complementando os health checks da Etapa 6.

## Como rodar

```powershell
./Invoke-TerraformValidation.ps1
```

## Testes

```powershell
Invoke-Pester ./tests/Diferenciacao.Tests.ps1 -Output Detailed
```

## Write-up

- **Técnica/conceito demonstrado:** IaC testável (Terraform + tflocal), scan de segurança shift-left (Checkov)
- **Evidência (validado 2026-08-06):** `tflocal apply` provisionou de verdade o bucket `app-terraform-bucket` com versionamento no LocalStack (reproduzido 2x — a segunda vez deu "No changes", confirmando idempotência); Checkov: **6 passou / 6 falhou** — os 6 que falharam são hardening não-crítico (KMS, access logging, replication cross-region, public access block, lifecycle, event notifications), esperado num bucket de laboratório; nenhum finding crítico (ACL pública, chave hard-coded — esses passaram); 2/2 testes Pester passando
- **Pré-requisitos novos instalados nesta sessão:** Terraform 1.15.8 (winget) e `terraform-local`/tflocal 0.26.0 (pip) — não existiam antes na máquina
- **Bug real corrigido:** o script imprimia `[OK]` no final sem checar exit code de nada (nem `tflocal apply`, nem Checkov) — agora falha de verdade se o apply quebrar, e não deixa o exit code do Checkov (sempre 1 quando há qualquer finding, mesmo hardening não-crítico) vazar como falha do script inteiro
- **Limitação observada:** `tflocal` cobre só os serviços habilitados no `SERVICES=` do LocalStack (Etapa 2); Conftest/OPA ficou só como ideia de extensão, não implementado (ver nota acima)

## Próxima etapa

`08-integracao-final/README.md`

⬅️ [Anterior: Sustentação](../06-sustentacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Integração Final](../08-integracao-final/README.md)

---
