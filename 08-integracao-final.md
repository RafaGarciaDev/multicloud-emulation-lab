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
- [ ] Commit + squash-merge + tag no git (ver [Etapa 9](09-git-workflow.md))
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

Volte ao índice e siga para o post de LinkedIn (`10-linkedin-post.md`).


## Testes — `tests/IntegracaoFinal.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 08 - Integração Ponta a Ponta" {

    Context "Rede" {
        It "Rede multicloud_net existe" {
            (docker network ls --filter "name=^multicloud_net$" --format "{{.Name}}") | Should -Be "multicloud_net"
        }
    }

    Context "Todos os serviços de pé simultaneamente (perfil 'all')" {
        It "Supabase, LocalStack, Azurite e LocalCloud respondem ao mesmo tempo" {
            $supabase   = Wait-ForHttp -Url "http://localhost:8000/auth/v1/health" -TimeoutSeconds 15
            $localstack = Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 15
            $azurite    = (Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue).TcpTestSucceeded
            $localcloud = Wait-ForHttp -Url "http://localhost:8080" -TimeoutSeconds 15

            $supabase   | Should -BeTrue
            $localstack | Should -BeTrue
            $azurite    | Should -BeTrue
            $localcloud | Should -BeTrue
        }
    }

    Context "Ciclo integração (rode manualmente antes: Test-Integration.ps1 da Etapa 5)" {
        It "Objeto de integração Supabase->LocalStack existe" -Skip:(-not $env:CYBERLAB_FULL_CYCLE) {
            $objects = docker compose exec -T localstack awslocal s3 ls s3://app-data/
            $objects | Should -Match "integration-test.txt"
        }
    }
}
```


## Scripts Mestres de Orquestração (usados desde a Etapa 0)


### `scripts/Common.ps1`
```powershell
# Common.ps1 — funções compartilhadas por todos os scripts do MultiCloud Emulation Lab
# Dot-source este arquivo no início de cada script: . "$PSScriptRoot/../scripts/Common.ps1"

function Write-Step {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "[OK] $Message" -ForegroundColor Green
}

function Write-Fail {
    param([Parameter(Mandatory)][string]$Message)
    Write-Host "[FALHOU] $Message" -ForegroundColor Red
}

function Test-DockerRunning {
    try {
        docker info *> $null
        if ($LASTEXITCODE -ne 0) { throw "docker info retornou erro" }
        return $true
    } catch {
        Write-Fail "Docker não está rodando. Abra o Docker Desktop e tente novamente."
        return $false
    }
}

function Wait-ForHttp {
    param(
        [Parameter(Mandatory)][string]$Url,
        [int]$TimeoutSeconds = 120,
        [int]$IntervalSeconds = 3,
        [int[]]$ExpectedStatusCodes = @(200, 401, 302, 404)
    )
    $elapsed = 0
    while ($elapsed -lt $TimeoutSeconds) {
        try {
            $resp = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 5 -SkipCertificateCheck -ErrorAction Stop
            if ($ExpectedStatusCodes -contains $resp.StatusCode) { return $true }
        } catch {
            if ($_.Exception.Response -and $ExpectedStatusCodes -contains [int]$_.Exception.Response.StatusCode) {
                return $true
            }
        }
        Start-Sleep -Seconds $IntervalSeconds
        $elapsed += $IntervalSeconds
    }
    return $false
}

function Get-ContainerHealth {
    param([Parameter(Mandatory)][string]$ContainerName)
    $inspect = docker inspect --format='{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' $ContainerName 2>$null
    if ($LASTEXITCODE -ne 0) { return "not-found" }
    return $inspect.Trim()
}

function Assert-ContainerRunning {
    param([Parameter(Mandatory)][string]$ContainerName)
    $status = Get-ContainerHealth -ContainerName $ContainerName
    return ($status -eq "running" -or $status -eq "healthy" -or $status -eq "no-healthcheck")
}

function New-ExternalNetworkIfMissing {
    param(
        [Parameter(Mandatory)][string]$Name,
        [string]$Subnet,
        [switch]$Internal
    )
    $exists = docker network ls --filter "name=^$Name$" --format "{{.Name}}"
    if ($exists -eq $Name) {
        Write-Ok "Rede '$Name' já existe."
        return
    }
    $args = @("network", "create", "--driver", "bridge")
    if ($Subnet) { $args += @("--subnet", $Subnet) }
    if ($Internal) { $args += "--internal" }
    $args += $Name
    docker @args | Out-Null
    Write-Ok "Rede '$Name' criada."
}
```


### `scripts/Start-Lab.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Sobe as etapas selecionadas do MultiCloud Emulation Lab.

.PARAMETER Stages
    Lista de etapas a subir. Aceita 'core' (= supabase) e 'all' (= tudo).

.EXAMPLE
    ./Start-Lab.ps1 -Stages core
    ./Start-Lab.ps1 -Stages core,localstack,azurite
    ./Start-Lab.ps1 -Stages all
#>
param(
    [Parameter(Mandatory)]
    [ValidateSet("core", "all", "supabase", "localstack", "azurite", "localcloud")]
    [string[]]$Stages
)

. "$PSScriptRoot/Common.ps1"
$root = Resolve-Path "$PSScriptRoot/.."

if (-not (Test-DockerRunning)) { exit 1 }

$stageMap = [ordered]@{
    "supabase"   = "01-supabase"
    "localstack" = "02-localstack"
    "azurite"    = "03-azurite"
    "localcloud" = "04-localcloud"
}

$resolved = @()
foreach ($s in $Stages) {
    switch ($s) {
        "core" { $resolved += @("supabase") }
        "all"  { $resolved += $stageMap.Keys }
        default { $resolved += $s }
    }
}
$resolved = $resolved | Select-Object -Unique

Write-Step "Etapas selecionadas: $($resolved -join ', ')"

foreach ($s in $resolved) {
    Write-Step "Subindo $($stageMap[$s])"
    Push-Location "$root/$($stageMap[$s])"
    if (Test-Path "Deploy.ps1") { ./Deploy.ps1 } else { docker compose up -d }
    Pop-Location
}

Write-Ok "Etapas selecionadas no ar. Rode ./scripts/Test-Lab.ps1 para validar."
```


### `scripts/Stop-Lab.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Derruba todas (ou uma etapa específica) do MultiCloud Emulation Lab.

.EXAMPLE
    ./Stop-Lab.ps1                  # derruba tudo
    ./Stop-Lab.ps1 -Stage localcloud
#>
param(
    [ValidateSet("all", "supabase", "localstack", "azurite", "localcloud")]
    [string]$Stage = "all"
)

. "$PSScriptRoot/Common.ps1"
$root = Resolve-Path "$PSScriptRoot/.."

$stageMap = [ordered]@{
    "localcloud" = "04-localcloud"
    "azurite"    = "03-azurite"
    "localstack" = "02-localstack"
    "supabase"   = "01-supabase"
}

$toStop = if ($Stage -eq "all") { $stageMap.Keys } else { @($Stage) }

foreach ($s in $toStop) {
    $folder = "$root/$($stageMap[$s])"
    if (Test-Path "$folder/docker-compose.yml") {
        Write-Step "Derrubando $s ($($stageMap[$s]))"
        Push-Location $folder
        docker compose down
        Pop-Location
    }
}

if ($Stage -eq "all") {
    Write-Step "Removendo rede externa do lab"
    docker network rm multicloud_net 2>$null | Out-Null
}

Write-Ok "Concluído."
```


### `scripts/Test-Lab.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Executa os testes Pester (*.Tests.ps1) do lab, de todas as etapas ou de uma só.

.EXAMPLE
    ./Test-Lab.ps1                     # roda todos os testes de todas as etapas
    ./Test-Lab.ps1 -Stage localstack   # roda só os testes da etapa localstack
#>
param(
    [string]$Stage = "all"
)

if (-not (Get-Module -ListAvailable -Name Pester | Where-Object { $_.Version -ge [version]"5.0.0" })) {
    Write-Host "Pester 5+ não encontrado. Instalando..." -ForegroundColor Yellow
    Install-Module -Name Pester -Force -SkipPublisherCheck -Scope CurrentUser -MinimumVersion 5.0.0
}

$root = Resolve-Path "$PSScriptRoot/.."

$folderMap = [ordered]@{
    "supabase"      = "01-supabase"
    "localstack"    = "02-localstack"
    "azurite"       = "03-azurite"
    "localcloud"    = "04-localcloud"
    "integracao"    = "05-integracao-customizacao"
    "sustentacao"   = "06-sustentacao"
    "diferenciacao" = "07-diferenciacao-iac"
    "final"         = "08-integracao-final"
}

if ($Stage -eq "all") {
    $paths = $folderMap.Values | ForEach-Object { "$root/$_/tests" }
} else {
    $paths = @("$root/$($folderMap[$Stage])/tests")
}

$paths = $paths | Where-Object { Test-Path $_ }

if ($paths.Count -eq 0) {
    Write-Host "Nenhuma pasta de testes encontrada para '$Stage'." -ForegroundColor Red
    exit 1
}

$config = New-PesterConfiguration
$config.Run.Path = $paths
$config.Output.Verbosity = "Detailed"
$config.TestResult.Enabled = $true
$config.TestResult.OutputPath = "$root/TestResults/results-$Stage-$(Get-Date -Format 'yyyyMMdd-HHmmss').xml"

New-Item -ItemType Directory -Force -Path "$root/TestResults" | Out-Null

Invoke-Pester -Configuration $config
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/08-integracao-final main
git add 08-integracao-final/ scripts/
git commit -m "feat(integracao-final): scripts mestres start/stop/test-lab e validacao end-to-end"

git checkout main
git merge --squash etapa/08-integracao-final
git commit -m "feat(integracao-final): etapa 08 - orquestracao completa do lab"
git tag v0.8-integracao-final
git push origin main --tags

git checkout -b etapa/09-git-workflow main
```

`main` agora reconstrói o lab inteiro, incluindo os scripts mestres de orquestração. Você está na branch `etapa/09-git-workflow`, pronto para **[Etapa 9 — Git & CI](09-git-workflow.md)**.

⬅️ [Anterior: Diferenciação / IaC](./07-diferenciacao-iac.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Git & CI](./09-git-workflow.md)

---
