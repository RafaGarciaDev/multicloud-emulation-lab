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
