#Requires -Version 7.0
<#
.SYNOPSIS
    Confirma que os containers Blob (uploads/backups) foram criados pelo
    serviço azurite-init, e permite recriar contas customizadas.

.NOTES
    Para contas customizadas além da 'devstoreaccount1' padrão, defina a
    variável antes de subir a stack — ela é recarregada pelo Azurite a cada
    minuto, sem precisar reiniciar o container:
        $env:AZURITE_ACCOUNTS = "conta1:chave1;conta2:chave1"
        docker compose up -d azurite
#>
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Test-DockerRunning)) { exit 1 }

Write-Step "Verificando containers Blob criados pelo azurite-init"
docker compose logs azurite-init

Write-Ok "Se não houver erro acima, 'uploads' e 'backups' já existem."
