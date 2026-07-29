#Requires -Version 7.0
<#
.SYNOPSIS
    Exporta as variáveis de ambiente do SDK do Google Cloud para a sessão
    PowerShell atual, apontando para o LocalCloud.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Lendo variáveis de ambiente do LocalCloud"
$envJson = Invoke-RestMethod "http://localhost:8080/_localcloud/env?format=json"
foreach ($prop in $envJson.PSObject.Properties) {
    Set-Item -Path "Env:$($prop.Name)" -Value $prop.Value
}

Write-Ok "Variáveis do SDK GCP exportadas para esta sessão. Teste com: gcloud storage ls gs://"
