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

⬅️ [Anterior: Fundação](../00-fundacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: LocalStack](../02-localstack/README.md)

---
