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
