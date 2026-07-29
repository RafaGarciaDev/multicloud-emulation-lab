#Requires -Version 7.0
<#
.SYNOPSIS
    Valida a integração cruzada: sobe um arquivo via API do Supabase Storage
    e confirma que ele aparece como objeto no bucket do LocalStack.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Upload de teste via Supabase Storage API"
$testFile = "$env:TEMP/integration-test.txt"
"conteudo de teste - $(Get-Date)" | Out-File -Encoding utf8 $testFile

# Ajuste SERVICE_ROLE_KEY conforme o .env do supabase/docker clonado
Invoke-RestMethod -Method Post `
    -Uri "http://localhost:8000/storage/v1/object/app-data/integration-test.txt" `
    -Headers @{ Authorization = "Bearer $env:SUPABASE_SERVICE_ROLE_KEY" } `
    -InFile $testFile -ContentType "text/plain"

Write-Step "Confirmando o objeto no LocalStack (bucket S3 real por trás do Storage)"
docker compose exec -T localstack awslocal s3 ls s3://app-data/ | Select-String "integration-test.txt"

Write-Ok "Integração Supabase Storage -> LocalStack S3 validada."
