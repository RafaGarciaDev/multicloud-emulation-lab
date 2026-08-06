# MultiCloud Emulation Lab — Índice

[![CI](https://github.com/RafaGarciaDev/multicloud-emulation-lab/actions/workflows/test-lab.yml/badge.svg)](https://github.com/RafaGarciaDev/multicloud-emulation-lab/actions/workflows/test-lab.yml)

Laboratório local de infraestrutura multi-cloud em Docker (Supabase + LocalStack + Azurite + LocalCloud), orquestrado via PowerShell, com testes Pester. Cada etapa é uma pasta com seu próprio README, tem sua própria branch Git, e liga para a anterior/próxima — comece pela Etapa 0 e siga em ordem.

## Status do projeto (atualizado 2026-08-06)

Etapas 01-09 validadas rodando de ponta a ponta, não só no papel — 25/29
testes Pester passando na suíte completa (as 4 falhas são a mesma limitação
documentada do LocalCloud, ver Etapa 04), CI verde nos 3 jobs a cada push.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/evidencias/architecture-dark.svg">
  <img src="docs/evidencias/architecture-light.svg" alt="Diagrama de arquitetura: Supabase self-hosted no centro, conectado por uma integração cruzada real (Storage → S3) ao LocalStack; Azurite e LocalCloud na mesma rede Docker sem integração cruzada; Terraform provisionando via tflocal">
</picture>

O diferencial deste lab não é subir 4 containers lado a lado — é que o
Storage do Supabase de fato grava objetos reais no bucket S3 do LocalStack
(seta destacada acima), e o Terraform provisiona infraestrutura versionada
contra o mesmo emulador. Cada write-up de etapa documenta os bugs reais
encontrados ao rodar o scaffold pela primeira vez (não só o "caminho feliz")
e as limitações honestas de cada emulador — ver especialmente a Etapa 04.

## Etapas

0. [Fundação](./00-fundacao/README.md) — pré-requisitos, instalação, primeiro commit
1. [Supabase](./01-supabase/README.md) — backend base: Postgres, Auth, Storage, Realtime
2. [LocalStack](./02-localstack/README.md) — emulador AWS: S3, DynamoDB, SQS, IAM
3. [Azurite](./03-azurite/README.md) — emulador Azure: Blob, Queue, Table Storage
4. [LocalCloud](./04-localcloud/README.md) — emulador GCP: Firestore, Pub/Sub, BigQuery...
5. [Integração & Customização](./05-integracao-customizacao/README.md) — seeds, init hooks, storage cruzado entre os 3 emuladores
6. [Sustentação](./06-sustentacao/README.md) — backup/restore, persistência, logs, monitoramento
7. [Diferenciação / IaC](./07-diferenciacao-iac/README.md) — Terraform, Terratest, CI/CD, Checkov
8. [Integração Final](./08-integracao-final/README.md) — scripts mestres, ciclo completo ponta a ponta
9. [Git & CI](./GIT_WORKFLOW.md) — estratégia de branches, tags, GitHub Actions
10. [Post de LinkedIn](./LINKEDIN_POST.md) — rascunho pronto pra publicar

## Como as etapas se amarram



00 Fundação
└─▶ 01 Supabase (backend base: Postgres/Auth/Storage/Realtime) ─────┐
└─▶ 02 LocalStack (AWS: S3, DynamoDB, SQS, IAM) │
└─▶ 03 Azurite (Azure: Blob, Queue, Table) │ todas dependem
└─▶ 04 LocalCloud (GCP: Firestore, Pub/Sub, BigQuery) │ da rede/stack
│ criada na etapa 01
└─▶ 05 Integração & Customização │
(seeds em cada emulador + Supabase Storage apontando │
para o próprio LocalStack — integração cruzada real) ◀───────┘
└─▶ 06 Sustentação (backup/restore, persistência, logs, HA honesta)
└─▶ 07 Diferenciação (Terraform/tflocal + Terratest + CI/CD + Checkov)
└─▶ 08 Integração Final (valida o ciclo completo end-to-end)
└─▶ 09 Git (versiona cada etapa, uma branch por etapa)
└─▶ 10 LinkedIn (publica o resultado)


## Requisitos

Docker Desktop (WSL2) · PowerShell 7+ · módulo Pester 5+ · Git · 8-10 GB de RAM (rodando por perfis/etapas, não tudo simultâneo — cada etapa explica o custo de RAM dela).

## Perfis de RAM sugeridos

| Perfil | Etapas | RAM aprox. |
|---|---|---|
| `core` | 01 (Supabase) | ~2 GB |
| `+ localstack` | + 02 | +0,5-1 GB |
| `+ azurite` | + 03 | +0,3 GB |
| `+ localcloud` | + 04 | +4 GB (`mem_limit` fixo do container) |
| `all` | 01+02+03+04 | ~7-8 GB |

Comece pela [Etapa 0 →](./00-fundacao/README.md)
