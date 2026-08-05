# Etapa 2 — LocalStack (Emulador AWS)

## Objetivo

Emular o ecossistema AWS localmente — S3, DynamoDB, SQS, IAM, Lambda — sem tocar em conta real, para praticar e documentar orquestração de infraestrutura cloud.

## ⚠️ Mudança crítica do LocalStack (2026)

Desde 23/03/2026 o LocalStack passou a ser distribuído como **imagem única** e exige `LOCALSTACK_AUTH_TOKEN` mesmo no tier gratuito ("Hobby", uso não-comercial), com versionamento por calendário (`2026.03.0`, `2026.04.0`...). Documente isso no seu README — mostra que você acompanha o ecossistema.

## Como rodar

```powershell
$env:LOCALSTACK_AUTH_TOKEN = "seu-token-aqui"
./Deploy.ps1
./Setup-Seed.ps1     # cria bucket S3, tabela DynamoDB e fila SQS de exemplo
```
Acesse: http://localhost:4566/_localstack/health

## Testes

```powershell
Invoke-Pester ./tests/LocalStack.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** emulação de ecossistema cloud completo (S3, DynamoDB, SQS, IAM), versionamento de bucket
- **Evidência:** `awslocal s3 ls` mostrando o bucket seed + print do health endpoint
- **Limitação observada:** LocalStack Community não reproduz 100% o comportamento de IAM/quotas da AWS real (algumas validações são simplificadas) — mencione isso no write-up

## Próxima etapa

`03-azurite/README.md`


## `docker-compose.yml`
```yaml
name: multicloud-localstack

networks:
  multicloud_net:
    external: true

services:
  localstack:
    container_name: multicloud-localstack
    image: localstack/localstack:2026.03.0
    ports:
      - "127.0.0.1:4566:4566"
      - "127.0.0.1:4510-4559:4510-4559"
    environment:
      - LOCALSTACK_AUTH_TOKEN=${LOCALSTACK_AUTH_TOKEN}
      - SERVICES=s3,sqs,sns,dynamodb,lambda,iam,secretsmanager
      - PERSISTENCE=1
    volumes:
      - localstack_data:/var/lib/localstack
      - /var/run/docker.sock:/var/run/docker.sock
      - ./init:/etc/localstack/init/ready.d
    networks:
      - multicloud_net
    healthcheck:
      test: ["CMD-SHELL", "curl -sf http://localhost:4566/_localstack/health || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 20s
    restart: unless-stopped

volumes:
  localstack_data:
```


## `init/01-seed.sh` (init hook — roda dentro do container Linux)
```bash
#!/bin/bash
awslocal s3 mb s3://app-data
awslocal s3api put-bucket-versioning --bucket app-data --versioning-configuration Status=Enabled
awslocal dynamodb create-table --table-name users \
  --attribute-definitions AttributeName=id,AttributeType=S \
  --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST
awslocal sqs create-queue --queue-name jobs
```


## `Deploy.ps1`
```powershell
#Requires -Version 7.0
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Test-DockerRunning)) { exit 1 }

if (-not $env:LOCALSTACK_AUTH_TOKEN) {
    Write-Fail "Defina `$env:LOCALSTACK_AUTH_TOKEN antes de rodar (obrigatório desde a 2026.03.0, mesmo no tier Hobby gratuito)."
    exit 1
}

Write-Step "Subindo LocalStack"
docker compose up -d

Write-Step "Aguardando health check"
if (Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 60) {
    Write-Ok "LocalStack no ar em http://localhost:4566"
} else {
    Write-Fail "LocalStack não respondeu a tempo — confira 'docker compose logs localstack'"
}
```


## `Setup-Seed.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Confirma que os init hooks (init/01-seed.sh) já populararam os recursos
    de exemplo. Útil para rodar manualmente se o container já estava de pé
    antes do hook ser adicionado.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Validando hooks de seed"
$ready = Invoke-RestMethod -Uri "http://localhost:4566/_localstack/init/ready"
if (-not $ready.completed) {
    Write-Fail "Init hooks ainda não terminaram. Aguarde alguns segundos e rode de novo."
    exit 1
}

Write-Ok "Seed completo. Recursos esperados: bucket 'app-data', tabela 'users', fila 'jobs'."
```


## Testes — `tests/LocalStack.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 02 - LocalStack (emulador AWS)" {

    Context "Containers" {
        It "multicloud-localstack está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-localstack" | Should -BeTrue
        }
    }

    Context "Serviço" {
        It "Health endpoint responde" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 30 | Should -BeTrue
        }
    }

    Context "Seed (rode após Setup-Seed.ps1)" {
        It "Bucket 'app-data' existe" {
            $buckets = aws --endpoint-url=http://localhost:4566 s3api list-buckets --query "Buckets[].Name" --output text
            $buckets | Should -Match "app-data"
        }
        It "Tabela DynamoDB 'users' existe" {
            $tables = aws --endpoint-url=http://localhost:4566 dynamodb list-tables --query "TableNames" --output text
            $tables | Should -Match "users"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/02-localstack main
git add 02-localstack/
git commit -m "feat(localstack): emulador aws com seed de s3, dynamodb e sqs"

git checkout main
git merge --squash etapa/02-localstack
git commit -m "feat(localstack): etapa 02 - emulador aws completo"
git tag v0.2-localstack
git push origin main --tags

git checkout -b etapa/03-azurite main
```

`main` agora reconstrói as Etapas 1 e 2 juntas. Você está na branch `etapa/03-azurite`, pronto para **[Etapa 3 — Azurite](03-azurite.md)**.

⬅️ [Anterior: Supabase](./01-supabase.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Azurite](./03-azurite.md)

---
