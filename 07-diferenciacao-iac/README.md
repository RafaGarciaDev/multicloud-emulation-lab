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

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** IaC testável (Terraform + tflocal + Terratest), scan de segurança shift-left (Checkov)
- **Evidência:** output do `tflocal apply` + relatório do Checkov sem findings críticos
- **Limitação observada:** `tflocal` cobre só os serviços habilitados no `SERVICES=` do LocalStack (Etapa 2) — amplie a lista se seu Terraform referenciar outros serviços

## Próxima etapa

`08-integracao-final/README.md`

⬅️ [Anterior: Sustentação](../06-sustentacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Integração Final](../08-integracao-final/README.md)

---
