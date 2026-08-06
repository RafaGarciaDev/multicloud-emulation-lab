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

## Write-up

- **Técnica/conceito demonstrado:** orquestração de backend multi-serviço (BaaS self-hosted, 11 containers), Auth, gateway API (Kong)
- **Evidência (validado 2026-08-04/06):** 3/3 testes Pester passando — Kong responde em `:8000`, `/auth/v1/health` retorna `name: GoTrue`, rede `multicloud_net` existe
- **Bugs reais corrigidos** (scaffold nunca antes executado):
  1. Override de rede só cobria `kong`/`auth`/`storage`/`db` — declarar `networks:` num override *substitui* a rede padrão do serviço em vez de somar, então `db` ficava isolado dos outros 7 serviços (rest, pooler, realtime, meta, studio, edge-functions, imgproxy). Corrigido colocando os 11 serviços na mesma rede.
  2. Porta `5432` conflitava com outro projeto na mesma máquina — resolvido com `POSTGRES_PORT=5433` no `.env` clonado (a mesma variável afeta host e conexões internas, então basta trocar uma vez).
  3. Testes desatualizados vs. versão atual: Kong hoje exige header `apikey` em toda rota (inclusive `/auth/v1/health`), e GoTrue ≥ v2.189 não retorna mais campo `status` no `/health` (retorna `name`/`version`).
- **Limitação observada:** segredos default do `.env.example` **nunca** devem ir para produção — os deste lab são os gerados na clonagem local, isolados no `.gitignore`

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

⬅️ [Anterior: Fundação](../00-fundacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: LocalStack](../02-localstack/README.md)

---
