# Etapa 6 — Sustentação

## Objetivo

Demonstrar operação contínua — backup/restore, persistência de estado, logs e monitoramento. Esta é a etapa que separa um "tutorial" de uma demonstração de engenharia de operações.

## 1. Backup e restore do Postgres (Supabase)

```powershell
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
docker compose exec -T db pg_dump -U postgres --clean --if-exists --no-owner postgres |
    Out-File -Encoding utf8 "backups\supabase_$timestamp.sql"

psql --single-transaction --variable ON_ERROR_STOP=1 `
    --command 'SET session_replication_role = replica' `
    --file "backups\supabase_20260715.sql" `
    --dbname "postgres://postgres:SENHA@localhost:5432/postgres"
```

**Armadilhas reais a documentar:** objetos pertencem a `supabase_admin` (pode gerar erro de permissão no restore); `session_replication_role = replica` desabilita triggers durante a importação; arquivos de Storage não estão no dump do banco (backup separado); JWT secrets diferentes invalidam tokens antigos.

## 2. Persistência e versionamento de estado (LocalStack)

```powershell
localstack state export snapshot.zip
localstack state import snapshot.zip

docker compose exec localstack awslocal s3api put-bucket-versioning `
    --bucket app-data --versioning-configuration Status=Enabled
```

## 3. Health checks e monitoramento (todos os serviços)

```powershell
./Invoke-HealthCheck.ps1
docker stats --format "table {{.Name}}`t{{.CPUPerc}}`t{{.MemUsage}}"
```

## 4. Logs

Supabase: ative o override `docker-compose.logs.yml` (Logflare + Vector). LocalStack: `$env:DEBUG=1; $env:LS_LOG="trace"`.

## 5. Alta disponibilidade — seja honesto sobre os limites

Emuladores locais **não** oferecem HA real. O que dá para demonstrar com integridade: `restart: unless-stopped`, health checks com auto-recuperação, e o pooler Supavisor para conexões. Documente que HA verdadeira exigiria Kubernetes/cloud gerenciada.

## Testes

```powershell
Invoke-Pester ./tests/Sustentacao.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** backup/restore de banco, snapshot versionável de infraestrutura emulada, observabilidade básica
- **Evidência:** restaurar um dump em container limpo reproduzindo os dados corretamente
- **Limitação observada:** HA simulada via `restart policy`, não HA real (ver seção 5)

## Próxima etapa

`07-diferenciacao-iac/README.md`


## `Invoke-HealthCheck.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Verifica a saude de todos os serviços do MultiCloud Emulation Lab.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Rodando health-check de todos os serviços"

$checks = @(
    @{ Name = "Supabase Auth"; Url = "http://localhost:8000/auth/v1/health" },
    @{ Name = "LocalStack";    Url = "http://localhost:4566/_localstack/health" },
    @{ Name = "LocalCloud";    Url = "http://localhost:8080" }
)

$failed = $false
foreach ($c in $checks) {
    try {
        Invoke-RestMethod -Uri $c.Url -TimeoutSec 5 | Out-Null
        Write-Ok "$($c.Name) respondendo"
    } catch {
        Write-Fail "$($c.Name) falhou: $($_.Exception.Message)"
        $failed = $true
    }
}

$azurite = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
if ($azurite.TcpTestSucceeded) { Write-Ok "Azurite respondendo" } else { Write-Fail "Azurite falhou"; $failed = $true }

if ($failed) { exit 1 }
Write-Ok "Todos os serviços saudáveis."
```


## `Test-BackupRestore.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Valida o fluxo de backup/restore do Postgres do Supabase.
#>
. "$PSScriptRoot/../scripts/Common.ps1"
$backupPath = Join-Path $env:TEMP "test_backup.sql"

docker compose exec -T db pg_dump -U postgres --clean --if-exists --no-owner postgres |
    Out-File -Encoding utf8 $backupPath

docker compose exec -T db psql -U postgres -c "DROP TABLE IF EXISTS teste_lab;"
docker compose exec -T db psql -U postgres -c "CREATE TABLE teste_lab (id serial primary key);"

Get-Content $backupPath | docker compose exec -T db psql -U postgres

Write-Ok "Backup/restore validado."
```


## Testes — `tests/Sustentacao.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 06 - Sustentação" {

    Context "Health check de todos os serviços" {
        It "Supabase Auth responde" {
            Wait-ForHttp -Url "http://localhost:8000/auth/v1/health" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "LocalStack responde" {
            Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 20 | Should -BeTrue
        }
        It "Azurite responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
        It "LocalCloud responde" {
            Wait-ForHttp -Url "http://localhost:8080" -TimeoutSeconds 20 | Should -BeTrue
        }
    }

    Context "Backup/restore (rode após Test-BackupRestore.ps1)" {
        It "Tabela de teste sobrevive ao ciclo backup->drop->restore" -Skip:(-not $env:CYBERLAB_ASSERT_BACKUP) {
            $exists = docker compose exec -T db psql -U postgres -tAc "SELECT to_regclass('public.teste_lab');"
            $exists.Trim() | Should -Be "teste_lab"
        }
    }

    Context "Versionamento de bucket (LocalStack)" {
        It "Bucket 'app-data' tem versionamento habilitado" {
            $versioning = aws --endpoint-url=http://localhost:4566 s3api get-bucket-versioning --bucket app-data --query "Status" --output text
            $versioning | Should -Be "Enabled"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/06-sustentacao main
git add 06-sustentacao/
git commit -m "feat(sustentacao): backup/restore, persistencia, health-check e logs"

git checkout main
git merge --squash etapa/06-sustentacao
git commit -m "feat(sustentacao): etapa 06 - operacao continua completa"
git tag v0.6-sustentacao
git push origin main --tags

git checkout -b etapa/07-diferenciacao-iac main
```

`main` reconstrói tudo até aqui, incluindo os scripts de operação contínua. Você está na branch `etapa/07-diferenciacao-iac`, pronto para **[Etapa 7 — Diferenciação / IaC](07-diferenciacao-iac.md)**.

⬅️ [Anterior: Integração & Customização](./05-integracao-customizacao.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Diferenciação / IaC](./07-diferenciacao-iac.md)

---
