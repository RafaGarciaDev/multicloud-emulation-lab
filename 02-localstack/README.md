# Etapa 2 — LocalStack (Emulador AWS)

## Objetivo

Emular o ecossistema AWS localmente — S3, DynamoDB, SQS, IAM, Lambda — sem tocar em conta real, para praticar e documentar orquestração de infraestrutura cloud.

## ⚠️ Mudança crítica do LocalStack (2026)

Desde 23/03/2026 o LocalStack passou a ser distribuído como **imagem única** e exige `LOCALSTACK_AUTH_TOKEN` mesmo no tier gratuito ("Hobby", uso não-comercial), com versionamento por calendário (`2026.03.0`, `2026.04.0`...). Documente isso no seu README — mostra que você acompanha o ecossistema.

## Como rodar

```powershell
$env:LOCALSTACK_AUTH_TOKEN = "seu-token-aqui"
./Deploy.ps1
./Setup-Seed.ps1     # cria bucket S3, tabela DynamoDB e fila SQS de exemplo
```
Acesse: http://localhost:4566/_localstack/health

## Testes

```powershell
Invoke-Pester ./tests/LocalStack.Tests.ps1 -Output Detailed
```

## Write-up

- **Técnica/conceito demonstrado:** emulação de ecossistema cloud completo (S3, DynamoDB, SQS, IAM), seed automatizado via init hooks
- **Evidência (validado 2026-08-04):** 4/4 testes Pester passando — bucket S3 `app-data`, tabela DynamoDB `users` e fila SQS `jobs` criados pelo seed, health endpoint respondendo
- **Sem bugs de scaffold nesta etapa** — só pré-requisitos externos: AWS CLI instalado + credenciais dummy obrigatórias mesmo contra o emulador (`aws configure set aws_access_key_id test` / `secret_access_key test` / `region us-east-1`) e `LOCALSTACK_AUTH_TOKEN` de uma conta free (Hobby) desde a mudança de licenciamento de 2026
- **Limitação observada:** LocalStack Community não reproduz 100% o comportamento de IAM/quotas da AWS real (algumas validações são simplificadas)

## Próxima etapa

`03-azurite/README.md`

⬅️ [Anterior: Supabase](../01-supabase/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Azurite](../03-azurite/README.md)

---
