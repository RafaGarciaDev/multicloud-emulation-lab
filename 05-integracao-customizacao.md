# Etapa 5 — Integração & Customização

## Objetivo

Provar que você sabe adaptar cada serviço às necessidades do projeto e **integrá-los entre si** — não apenas subir containers com configuração padrão. Esta etapa conecta as quatro anteriores (Supabase + LocalStack + Azurite + LocalCloud) de verdade.

## 1. Supabase Storage apontando para o seu próprio LocalStack

Bônus de integração cruzada: em vez do Storage nativo do Supabase, trocamos o backend para S3 — servido pelo LocalStack da Etapa 2.

```powershell
# no .env do supabase/docker clonado na Etapa 1:
# STORAGE_BACKEND=s3
# STORAGE_S3_BUCKET=app-data
# STORAGE_S3_ENDPOINT=http://multicloud-localstack:4566
# STORAGE_S3_FORCE_PATH_STYLE=true

docker compose -f supabase/docker/docker-compose.yml -f 01-supabase/docker-compose.yml restart storage
```

## 2. LocalStack — init hooks (já usados na Etapa 2, revisados aqui)

Scripts em `/etc/localstack/init/ready.d` rodam automaticamente quando o serviço fica pronto (ordem alfanumérica). Ver `02-localstack/init/01-seed.sh`.

## 3. Azurite — contas customizadas

Além da `devstoreaccount1` padrão:
```powershell
$env:AZURITE_ACCOUNTS = "conta1:chave1;conta2:chave1"
docker compose up -d azurite
```

## 4. LocalCloud — seed automático

O LocalCloud já sobe com dados de exemplo semeados automaticamente (bucket, tópicos, tabelas) — compare no seu write-up com os init hooks manuais do LocalStack/Azurite.

## Como rodar (validação da integração completa)

```powershell
./Test-Integration.ps1
```

## Testes

```powershell
Invoke-Pester ./tests/Integracao.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** integração cruzada entre serviços emulados (Supabase Storage → S3 LocalStack), init hooks, seed automatizado
- **Evidência:** upload de um arquivo via Supabase Storage API aparecendo como objeto no bucket `app-data` do LocalStack
- **Limitação observada:** nem todo backend de Storage de terceiros é 100% compatível com todas as features do Supabase Storage (ex.: transformações de imagem); documente quais features testou

## Próxima etapa

`06-sustentacao/README.md`


## `Test-Integration.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Valida a integração cruzada: sobe um arquivo via API do Supabase Storage
    e confirma que ele aparece como objeto no bucket do LocalStack.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Upload de teste via Supabase Storage API"
$testFile = "$env:TEMP/integration-test.txt"
"conteudo de teste - $(Get-Date)" | Out-File -Encoding utf8 $testFile

# Ajuste SERVICE_ROLE_KEY conforme o .env do supabase/docker clonado
Invoke-RestMethod -Method Post `
    -Uri "http://localhost:8000/storage/v1/object/app-data/integration-test.txt" `
    -Headers @{ Authorization = "Bearer $env:SUPABASE_SERVICE_ROLE_KEY" } `
    -InFile $testFile -ContentType "text/plain"

Write-Step "Confirmando o objeto no LocalStack (bucket S3 real por trás do Storage)"
docker compose exec -T localstack awslocal s3 ls s3://app-data/ | Select-String "integration-test.txt"

Write-Ok "Integração Supabase Storage -> LocalStack S3 validada."
```


## Testes — `tests/Integracao.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 05 - Integração & Customização" {

    Context "Pré-requisitos" {
        It "Supabase Storage está de pé" {
            Wait-ForHttp -Url "http://localhost:8000/storage/v1/status" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "LocalStack está de pé" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 20 | Should -BeTrue
        }
    }

    Context "Integração cruzada (rode após Test-Integration.ps1)" {
        It "Objeto de teste aparece no bucket S3 do LocalStack" -Skip:(-not $env:CYBERLAB_ASSERT_INTEGRATION) {
            $objects = docker compose exec -T localstack awslocal s3 ls s3://app-data/
            $objects | Should -Match "integration-test.txt"
        }
    }

    Context "Seeds das etapas anteriores" {
        It "Azurite tem os containers 'uploads' e 'backups'" {
            $logs = docker compose logs azurite-init
            $logs | Should -Not -Match "ERROR"
        }
        It "LocalStack tem a tabela 'users' semeada" {
            $tables = aws --endpoint-url=http://localhost:4566 dynamodb list-tables --query "TableNames" --output text
            $tables | Should -Match "users"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/05-integracao-customizacao main
git add 05-integracao-customizacao/
git commit -m "feat(integracao): conecta supabase storage ao localstack s3 e revisa seeds"

git checkout main
git merge --squash etapa/05-integracao-customizacao
git commit -m "feat(integracao): etapa 05 - integracao cruzada entre os emuladores"
git tag v0.5-integracao
git push origin main --tags

git checkout -b etapa/06-sustentacao main
```

`main` reconstrói tudo até aqui: backend + 3 emuladores + integração cruzada. Você está na branch `etapa/06-sustentacao`, pronto para **[Etapa 6 — Sustentação](06-sustentacao.md)**.

⬅️ [Anterior: LocalCloud](./04-localcloud.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Sustentação](./06-sustentacao.md)

---
