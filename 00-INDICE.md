# MultiCloud Emulation Lab — Índice

Laboratório local de infraestrutura multi-cloud em Docker (Supabase + LocalStack + Azurite + LocalCloud), orquestrado via PowerShell, com testes Pester. Cada etapa é um arquivo separado, tem sua própria branch Git, e liga para o anterior/próximo — comece pela Etapa 0 e siga em ordem.

## Etapas

0. [Fundação](./00-fundacao.md) — pré-requisitos, instalação, primeiro commit
1. [Supabase](./01-supabase.md) — backend base: Postgres, Auth, Storage, Realtime
2. [LocalStack](./02-localstack.md) — emulador AWS: S3, DynamoDB, SQS, IAM
3. [Azurite](./03-azurite.md) — emulador Azure: Blob, Queue, Table Storage
4. [LocalCloud](./04-localcloud.md) — emulador GCP: Firestore, Pub/Sub, BigQuery...
5. [Integração & Customização](./05-integracao-customizacao.md) — seeds, init hooks, storage cruzado entre os 3 emuladores
6. [Sustentação](./06-sustentacao.md) — backup/restore, persistência, logs, monitoramento
7. [Diferenciação / IaC](./07-diferenciacao-iac.md) — Terraform, Terratest, CI/CD, Checkov
8. [Integração Final](./08-integracao-final.md) — scripts mestres, ciclo completo ponta a ponta
9. [Git & CI](./09-git-workflow.md) — estratégia de branches, tags, GitHub Actions
10. [Post de LinkedIn](./10-linkedin-post.md) — rascunho pronto pra publicar

## Como as etapas se amarram

```
00 Fundação
 └─▶ 01 Supabase (backend base: Postgres/Auth/Storage/Realtime) ─────┐
      └─▶ 02 LocalStack (AWS: S3, DynamoDB, SQS, IAM)                │
      └─▶ 03 Azurite (Azure: Blob, Queue, Table)                     │  todas dependem
      └─▶ 04 LocalCloud (GCP: Firestore, Pub/Sub, BigQuery)          │  da rede/stack
                                                                      │  criada na etapa 01
 └─▶ 05 Integração & Customização                                    │
      (seeds em cada emulador + Supabase Storage apontando            │
       para o próprio LocalStack — integração cruzada real)  ◀───────┘
 └─▶ 06 Sustentação (backup/restore, persistência, logs, HA honesta)
 └─▶ 07 Diferenciação (Terraform/tflocal + Terratest + CI/CD + Checkov)
 └─▶ 08 Integração Final (valida o ciclo completo end-to-end)
 └─▶ 09 Git (versiona cada etapa, uma branch por etapa)
 └─▶ 10 LinkedIn (publica o resultado)
```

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

Comece pela [Etapa 0 →](./00-fundacao.md)
