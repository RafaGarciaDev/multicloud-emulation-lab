# Etapa 1 — Supabase (Backend Base)

## Objetivo

Colocar de pé o backend genérico do lab: Postgres, Auth, Storage, Realtime e Edge Functions via Supabase self-hosted. É a fundação sobre a qual as etapas 02-04 (emuladores de nuvem) vão se integrar mais adiante (Etapa 5).

## Por que clonar o repositório oficial em vez de escrever nosso compose?

O deployment do Supabase self-hosted envolve mais de 10 serviços coordenados (Kong, GoTrue, PostgREST, Realtime, Storage API, Studio, Postgres, etc.) com variáveis de ambiente e segredos já calibrados pelo próprio time da Supabase. Reescrever isso manualmente é frágil e foge do escopo do lab. `Deploy.ps1` clona o [repositório oficial](https://github.com/supabase/supabase) (pasta `docker/`) e aplica apenas os ajustes necessários via `.env`.

## Como rodar

```powershell
./Deploy.ps1
```
Acesse:
- Supabase Studio: http://localhost:8000 (Kong gateway na frente de todos os serviços)
- Auth health: http://localhost:8000/auth/v1/health

## Testes

```powershell
Invoke-Pester ./tests/Supabase.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** orquestração de backend multi-serviço (BaaS self-hosted), Auth/RLS, gateway API (Kong)
- **Evidência:** print do Supabase Studio + `Invoke-RestMethod` retornando `status: ok`
- **Limitação observada:** segredos default do `.env.example` **nunca** devem ir para produção — documente que você gerou os seus próprios (`JWT_SECRET`, `ANON_KEY`, `SERVICE_ROLE_KEY`)

## Próxima etapa

`02-localstack/README.md`


## `docker-compose.yml` (override aplicado sobre o clone oficial)
```yaml
name: multicloud-supabase

# Este arquivo é combinado com o docker-compose.yml oficial clonado pelo
# Deploy.ps1: docker compose -f supabase/docker/docker-compose.yml -f docker-compose.yml up -d
# Ele só ajusta rede/portas para conversar com as etapas seguintes (02-04).

networks:
  multicloud_net:
    name: multicloud_net
    driver: bridge

services:
  kong:
    networks:
      - multicloud_net

  auth:
    networks:
      - multicloud_net

  storage:
    networks:
      - multicloud_net

  db:
    networks:
      - multicloud_net
```


## `Deploy.ps1`
```powershell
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
```


## Testes — `tests/Supabase.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 01 - Supabase (backend base)" {

    Context "Serviço" {
        It "Kong (gateway) responde em http://localhost:8000" {
            Wait-ForHttp -Url "http://localhost:8000" -TimeoutSeconds 30 -ExpectedStatusCodes @(200, 404) | Should -BeTrue
        }
        It "Auth health retorna status ok" {
            $health = Invoke-RestMethod -Uri "http://localhost:8000/auth/v1/health" -TimeoutSec 10
            $health.status | Should -Be "ok"
        }
    }

    Context "Rede" {
        It "Rede multicloud_net existe" {
            (docker network ls --filter "name=^multicloud_net$" --format "{{.Name}}") | Should -Be "multicloud_net"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/01-supabase main
git add 01-supabase/
git commit -m "feat(supabase): sobe backend base self-hosted (postgres, auth, storage, realtime)"

git checkout main
git merge --squash etapa/01-supabase
git commit -m "feat(supabase): etapa 01 - backend base completo"
git tag v0.1-supabase
git push origin main --tags

git checkout -b etapa/02-localstack main
```

Ao final deste bloco, `main` já contém a Etapa 1 inteira reconstruída, e você já está na branch `etapa/02-localstack`, pronto para continuar em **[Etapa 2 — LocalStack](02-localstack.md)** exatamente de onde parou.

⬅️ [Anterior: Fundação](./00-fundacao.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: LocalStack](./02-localstack.md)

---
