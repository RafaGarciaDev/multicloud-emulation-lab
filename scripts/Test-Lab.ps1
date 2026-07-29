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
