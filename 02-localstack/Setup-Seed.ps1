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
