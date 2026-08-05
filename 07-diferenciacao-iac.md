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

Combine com o **Terraform Test Framework** (nativo, 1.6+) ou **Terratest** (Go) para validar a infraestrutura provisionada. Adicione **Checkov** (scan de segurança) e **Conftest/OPA** (policies, ex.: "buckets devem começar com `app-`", "versioning obrigatório") para um pipeline "shift-left" completo.

## 2. CI/CD com GitHub Actions

Ver workflow completo na [Etapa 9 — Git & CI](09-git-workflow.md#githubworkflowstestlabyml).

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


## `infra/main.tf`
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
}

resource "aws_s3_bucket" "app_bucket" {
  bucket = "app-terraform-bucket"
}

resource "aws_s3_bucket_versioning" "app_bucket_versioning" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}
```


## `infra/policy/versioning.rego` (Conftest/OPA)
```rego
package main

deny[msg] {
  input.resource.aws_s3_bucket_versioning[_].versioning_configuration.status != "Enabled"
  msg := "todo bucket S3 precisa ter versionamento habilitado"
}
```


## `Invoke-TerraformValidation.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Roda tflocal contra o LocalStack (Etapa 2) e valida com Checkov.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Assert-ContainerRunning -ContainerName "multicloud-localstack")) {
    Write-Fail "LocalStack (Etapa 2) não está rodando."
    exit 1
}

Push-Location "$PSScriptRoot/infra"

Write-Step "tflocal init/apply"
tflocal init
tflocal apply -auto-approve

Write-Step "Checkov (scan de segurança)"
docker run --rm -v "${PWD}:/tf" bridgecrew/checkov -d /tf

Pop-Location
Write-Ok "Validação de IaC concluída."
```


## Testes — `tests/Diferenciacao.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 07 - Diferenciação / IaC" {

    Context "Recursos provisionados via Terraform" {
        It "Bucket 'app-terraform-bucket' existe no LocalStack" {
            $buckets = aws --endpoint-url=http://localhost:4566 s3api list-buckets --query "Buckets[].Name" --output text
            $buckets | Should -Match "app-terraform-bucket"
        }
        It "Bucket tem versionamento habilitado (policy shift-left)" {
            $versioning = aws --endpoint-url=http://localhost:4566 s3api get-bucket-versioning --bucket app-terraform-bucket --query "Status" --output text
            $versioning | Should -Be "Enabled"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/07-diferenciacao-iac main
git add 07-diferenciacao-iac/
git commit -m "feat(diferenciacao): terraform, tflocal, terratest e checkov"

git checkout main
git merge --squash etapa/07-diferenciacao-iac
git commit -m "feat(diferenciacao): etapa 07 - iac testavel completo"
git tag v0.7-diferenciacao
git push origin main --tags

git checkout -b etapa/08-integracao-final main
```

`main` reconstrói todas as 7 etapas técnicas. Você está na branch `etapa/08-integracao-final`, pronto para **[Etapa 8 — Integração Final](08-integracao-final.md)**.

⬅️ [Anterior: Sustentação](./06-sustentacao.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Integração Final](./08-integracao-final.md)

---
