# Etapa 5 — Integração & Customização

## Objetivo

Provar que você sabe adaptar cada serviço às necessidades do projeto e **integrá-los entre si** — não apenas subir containers com configuração padrão. Esta etapa conecta as quatro anteriores (Supabase + LocalStack + Azurite + LocalCloud) de verdade.

## 1. Supabase Storage apontando para o seu próprio LocalStack

Bônus de integração cruzada: em vez do Storage nativo do Supabase, trocamos o backend para S3 — servido pelo LocalStack da Etapa 2.

```powershell
# já aplicado via override em 01-supabase/docker-compose.yml (serviço storage):
# STORAGE_BACKEND=s3
# GLOBAL_S3_BUCKET=app-data
# GLOBAL_S3_ENDPOINT=http://multicloud-localstack:4566
# GLOBAL_S3_FORCE_PATH_STYLE=true
# AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY=test (credenciais dummy do LocalStack)
#
# Nota: os nomes reais das variáveis no storage-api v1.60.4 são GLOBAL_S3_*,
# não STORAGE_S3_* — texto anterior deste README citava os nomes errados.

Push-Location "01-supabase/supabase/docker"
docker compose -f docker-compose.yml -f ../../docker-compose.yml up -d storage
Pop-Location
```

## 2. LocalStack — init hooks (já usados na Etapa 2, revisados aqui)

Scripts em `/etc/localstack/init/ready.d` rodam automaticamente quando o serviço fica pronto (ordem alfanumérica). Ver `02-localstack/init/01-seed.sh`.

## 3. Azurite — contas customizadas

Além da `devstoreaccount1` padrão:
```powershell
$env:AZURITE_ACCOUNTS = "conta1:chave1;conta2:chave1"
docker compose up -d azurite
```

## 4. LocalCloud — seed automático

O LocalCloud já sobe com dados de exemplo semeados automaticamente (bucket, tópicos, tabelas) — compare no seu write-up com os init hooks manuais do LocalStack/Azurite.

## Como rodar (validação da integração completa)

```powershell
./Test-Integration.ps1
```

## Testes

```powershell
Invoke-Pester ./tests/Integracao.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** integração cruzada entre serviços emulados (Supabase Storage → S3 LocalStack), init hooks, seed automatizado
- **Evidência:** upload de um arquivo via Supabase Storage API aparecendo como objeto no bucket `app-data` do LocalStack
- **Limitação observada:** nem todo backend de Storage de terceiros é 100% compatível com todas as features do Supabase Storage (ex.: transformações de imagem); documente quais features testou

## Próxima etapa

`06-sustentacao/README.md`

⬅️ [Anterior: LocalCloud](../04-localcloud/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Sustentação](../06-sustentacao/README.md)

---
