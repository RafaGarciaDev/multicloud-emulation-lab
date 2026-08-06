# Etapa 6 — Sustentação

## Objetivo

Demonstrar operação contínua — backup/restore, persistência de estado, logs e monitoramento. Esta é a etapa que separa um "tutorial" de uma demonstração de engenharia de operações.

## 1. Backup e restore do Postgres (Supabase)

```powershell
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
docker exec supabase-db pg_dump -U postgres --clean --if-exists --no-owner postgres |
    Out-File -Encoding utf8 "backups\supabase_$timestamp.sql"

Get-Content "backups\supabase_20260715.sql" | docker exec -i supabase-db psql -U postgres
```
(`docker compose exec` exige um `docker-compose.yml` no diretório atual — como o
container tem nome fixo `supabase-db`, `docker exec` funciona de qualquer pasta.)

**Armadilhas reais a documentar:** objetos pertencem a `supabase_admin` (pode gerar erro de permissão no restore); `session_replication_role = replica` desabilita triggers durante a importação; arquivos de Storage não estão no dump do banco (backup separado); JWT secrets diferentes invalidam tokens antigos.

## 2. Persistência e versionamento de estado (LocalStack)

```powershell
localstack state export snapshot.zip
localstack state import snapshot.zip

aws --endpoint-url=http://localhost:4566 s3api put-bucket-versioning `
    --bucket app-data --versioning-configuration Status=Enabled
```

## 3. Health checks e monitoramento (todos os serviços)

```powershell
./Invoke-HealthCheck.ps1
docker stats --format "table {{.Name}}`t{{.CPUPerc}}`t{{.MemUsage}}"
```

## 4. Logs

Supabase: ative o override `docker-compose.logs.yml` (Logflare + Vector). LocalStack: `$env:DEBUG=1; $env:LS_LOG="trace"`.

## 5. Alta disponibilidade — seja honesto sobre os limites

Emuladores locais **não** oferecem HA real. O que dá para demonstrar com integridade: `restart: unless-stopped`, health checks com auto-recuperação, e o pooler Supavisor para conexões. Documente que HA verdadeira exigiria Kubernetes/cloud gerenciada.

## Testes

```powershell
Invoke-Pester ./tests/Sustentacao.Tests.ps1 -Output Detailed
```

## Write-up

- **Técnica/conceito demonstrado:** backup/restore de banco, versionamento de bucket, health-check de todos os serviços
- **Evidência (validado 2026-08-06):** tabela `teste_lab` com dado inserido antes do backup sobreviveu ao ciclo dump → drop → restore, confirmado consultando o banco depois; bucket `app-data` com versionamento `Enabled`; 5/6 testes Pester passando (a 6ª falha é a limitação conhecida do LocalCloud, não um bug — ver Etapa 04)
- **Bugs reais corrigidos** (primeira vez que esta etapa rodou de ponta a ponta):
  1. **A ordem do script de backup/restore estava invertida** — o dump acontecia *antes* de criar a tabela de teste, então o teste "passava" sem o backup proteger nada de verdade (a tabela sobrevivia só porque nunca era tocada pelo restore). Reordenado para criar+inserir dado → backup → drop → restore.
  2. Health check da Auth não enviava o header `apikey` exigido pelo Kong (401 sem ele)
  3. LocalCloud checado na porta `8080` (na verdade `cyberlab-zabbix-web` nesta máquina) em vez da `8090` remapeada na Etapa 04
  4. `docker compose exec -T db` sem contexto de compose válido → trocado por `docker exec supabase-db`
- **Armadilha real documentada:** o usuário `postgres` no Supabase self-hosted **não é superuser de verdade** (vários objetos do sistema pertencem a `supabase_admin`) — os erros `permission denied`/`must be owner` que aparecem durante o restore são esperados e tolerados por `--if-exists`, não indicam falha
- **Limitação observada:** HA simulada via `restart policy`, não HA real (ver seção 5)

## Próxima etapa

`07-diferenciacao-iac/README.md`

⬅️ [Anterior: Integração & Customização](../05-integracao-customizacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Diferenciação / IaC](../07-diferenciacao-iac/README.md)

---
