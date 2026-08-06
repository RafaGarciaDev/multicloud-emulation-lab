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

## Write-up

- **Técnica/conceito demonstrado:** integração cruzada real entre serviços emulados (Supabase Storage → S3 LocalStack), init hooks, seed automatizado
- **Evidência (validado 2026-08-06):** upload de `integration-test.txt` via API do Supabase Storage confirmado como objeto real dentro do bucket `app-data` do LocalStack (`aws s3 ls --recursive`); 5/5 testes Pester passando
- **Bugs reais corrigidos** (primeira vez que esta etapa rodou de ponta a ponta):
  1. README citava variáveis erradas (`STORAGE_S3_*` não existe no storage-api v1.60.4; o certo é `GLOBAL_S3_*`)
  2. Faltava o bucket **lógico** `app-data` no próprio Supabase Storage — ele mantém seu próprio registro no Postgres, o bucket S3 físico existir no LocalStack não basta
  3. `Test-Integration.ps1` e o teste Pester usavam `docker compose exec` sem contexto de compose válido na pasta da etapa → trocado por `docker exec` com nome fixo do container
  4. Faltava `--recursive` no `s3 ls`: o storage-api aninha a chave do objeto como `{tenant}/{bucket}/{objeto}/{uuid}`, não aparece numa listagem rasa
  5. O script não validava o resultado real do upload — imprimia `[OK]` mesmo quando a integração falhava
- **Limitação observada:** nem todo backend de Storage de terceiros é 100% compatível com todas as features do Supabase Storage (ex.: transformações de imagem, que dependem do backend nativo) — não testado neste lab

## Próxima etapa

`06-sustentacao/README.md`

⬅️ [Anterior: LocalCloud](../04-localcloud/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Sustentação](../06-sustentacao/README.md)

---
