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

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** backup/restore de banco, snapshot versionável de infraestrutura emulada, observabilidade básica
- **Evidência:** restaurar um dump em container limpo reproduzindo os dados corretamente
- **Limitação observada:** HA simulada via `restart policy`, não HA real (ver seção 5)

## Próxima etapa

`07-diferenciacao-iac/README.md`

⬅️ [Anterior: Integração & Customização](../05-integracao-customizacao/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Diferenciação / IaC](../07-diferenciacao-iac/README.md)

---
