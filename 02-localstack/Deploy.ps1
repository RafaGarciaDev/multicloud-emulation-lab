#Requires -Version 7.0
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Test-DockerRunning)) { exit 1 }

if (-not $env:LOCALSTACK_AUTH_TOKEN) {
    Write-Fail "Defina `$env:LOCALSTACK_AUTH_TOKEN antes de rodar (obrigatório desde a 2026.03.0, mesmo no tier Hobby gratuito)."
    exit 1
}

Write-Step "Subindo LocalStack"
docker compose up -d

Write-Step "Aguardando health check"
if (Wait-ForHttp -Url "http://localhost:4566/_localstack/health" -TimeoutSeconds 60) {
    Write-Ok "LocalStack no ar em http://localhost:4566"
} else {
    Write-Fail "LocalStack não respondeu a tempo — confira 'docker compose logs localstack'"
}
