#Requires -Version 7.0
<#
.SYNOPSIS
    Clona (ou atualiza) o repositório oficial do Supabase e sobe o backend
    self-hosted, aplicando o override de rede desta etapa.

.NOTES
    Por que clonar o repo oficial em vez de escrever nosso próprio compose?
    O deployment self-hosted do Supabase coordena 10+ serviços com segredos e
    variáveis já calibrados pelo time do produto — reescrever isso manualmente
    é frágil. Repo: https://github.com/supabase/supabase
#>
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Test-DockerRunning)) { exit 1 }

$repoPath = "$PSScriptRoot/supabase"

if (-not (Test-Path $repoPath)) {
    Write-Step "Clonando supabase (docker/)"
    git clone --depth 1 https://github.com/supabase/supabase.git $repoPath
} else {
    Write-Ok "supabase já clonado em $repoPath"
}

Push-Location "$repoPath/docker"
if (-not (Test-Path ".env")) {
    Write-Step "Criando .env a partir do .env.example"
    Copy-Item .env.example .env
    Write-Fail "IMPORTANTE: edite $repoPath/docker/.env e gere seus próprios JWT_SECRET, ANON_KEY e SERVICE_ROLE_KEY antes de expor este lab a qualquer rede não-isolada."
}

Write-Step "Subindo Supabase self-hosted + override de rede desta etapa"
docker compose -f docker-compose.yml -f "$PSScriptRoot/docker-compose.yml" up -d
Pop-Location

Write-Step "Aguardando Supabase Auth"
if (Wait-ForHttp -Url "http://localhost:8000/auth/v1/health" -TimeoutSeconds 120) {
    Write-Ok "Supabase no ar em http://localhost:8000"
} else {
    Write-Fail "Auth não respondeu a tempo — confira 'docker compose logs auth' dentro do repo clonado"
}
