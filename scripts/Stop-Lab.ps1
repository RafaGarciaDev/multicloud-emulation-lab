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
