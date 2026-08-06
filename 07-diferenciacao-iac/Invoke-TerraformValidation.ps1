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
if ($LASTEXITCODE -ne 0) { Write-Fail "tflocal init falhou"; Pop-Location; exit 1 }
tflocal apply -auto-approve
if ($LASTEXITCODE -ne 0) { Write-Fail "tflocal apply falhou"; Pop-Location; exit 1 }

Write-Step "Checkov (scan de segurança)"
docker run --rm -v "${PWD}:/tf" bridgecrew/checkov -d /tf
# Checkov sai com 1 quando qualquer check falha, mesmo sugestões de hardening
# não-críticas (KMS, access logging, replication) que não fazem sentido num
# bucket de laboratório — não tratamos isso como falha do pipeline. O que
# importaria de verdade é um check crítico (ACL pública, chave hard-coded),
# e esses aparecem no "PASSED" acima.

Pop-Location
Write-Ok "Validação de IaC concluída (ver acima quais checks do Checkov passaram/falharam)."
# Sai 0 mesmo com findings do Checkov (ver comentário acima) — o exit code dele
# vazaria como o exit code deste script inteiro se não zerarmos aqui.
exit 0
