# MultiCloud Emulation Lab

[![CI](https://github.com/RafaGarciaDev/multicloud-emulation-lab/actions/workflows/test-lab.yml/badge.svg)](https://github.com/RafaGarciaDev/multicloud-emulation-lab/actions/workflows/test-lab.yml)
![Pester](https://img.shields.io/badge/Pester-25%2F29%20passando-57B98A)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-tflocal-7B42BC?logo=terraform&logoColor=white)

**Um backend real (Supabase self-hosted) integrado de verdade a três
emuladores de nuvem — AWS, Azure e GCP — 100% em Docker, sem gastar um
centavo em nuvem de fato.**

A maioria dos labs "multi-cloud" que se vê por aí sobe os emuladores lado a
lado e chama isso de integração. Este não: o Storage do Supabase grava
objetos **reais** dentro de um bucket S3 do LocalStack via
`GLOBAL_S3_ENDPOINT` — testado, reproduzível, com o objeto confirmado do
outro lado. Não é print de comando que "funcionou uma vez": é uma suíte
Pester que roda de novo e prova isso a cada push.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/evidencias/architecture-dark.svg">
  <img src="docs/evidencias/architecture-light.svg" alt="Diagrama de arquitetura: Supabase self-hosted no centro, conectado por uma integração cruzada real (Storage → S3) ao LocalStack; Azurite e LocalCloud na mesma rede Docker sem integração cruzada; Terraform provisionando via tflocal">
</picture>

## Destaques

- 🔁 **Integração cruzada real** — Storage do Supabase → bucket S3 do
  LocalStack, não containers isolados chamados de "multi-cloud"
- 🐛 **17 bugs reais** encontrados e corrigidos ao rodar o projeto pela
  primeira vez — não bugs do meu código, bugs do próprio ecossistema (Kong
  exigindo header em toda rota, ordem invertida num script de backup, CI
  vermelha desde o primeiro push por um `docker-compose.yml` mal validado)
- ✅ **25/29 testes Pester** passando na suíte completa — as 4 falhas
  restantes são uma única limitação de arquitetura documentada, não bugs
- 🏗️ **IaC testável** — Terraform + `tflocal` provisionando (e validando
  com Checkov) infraestrutura real contra o LocalStack
- 🟢 **CI verde** a cada push — sintaxe de compose, lint PowerShell e
  `terraform validate`
- 📝 **Limitações documentadas, não escondidas** — cada emulador tem um
  "até aqui e não mais" escrito no README da sua etapa

## Quickstart

```powershell
git clone https://github.com/RafaGarciaDev/multicloud-emulation-lab.git
cd multicloud-emulation-lab
./scripts/Start-Lab.ps1 -Stages core
./scripts/Test-Lab.ps1 -Stage supabase
```
Isso sobe só o Supabase (~2GB de RAM) e roda os 3 testes da Etapa 01.
Guia completo — todas as etapas, todos os comandos reais, incluindo os
gotchas de Windows (permissões, paths longos) — em
**[COMO-TESTAR.md](./COMO-TESTAR.md)**.

## Stack

| Camada | Tecnologia |
|---|---|
| Backend | Supabase self-hosted (Postgres, GoTrue, PostgREST, Realtime, Storage, Kong) |
| AWS | LocalStack (S3, DynamoDB, SQS, IAM) |
| Azure | Azurite (Blob, Queue Storage) |
| GCP | LocalCloud (Firestore, Pub/Sub, BigQuery, Spanner, Bigtable, GCS) |
| IaC | Terraform + `tflocal` |
| Segurança | Checkov (scan shift-left) |
| Orquestração | Docker Compose + PowerShell |
| Testes | Pester 5 |
| CI | GitHub Actions |

## Como o projeto foi construído

Cada etapa vive na sua própria pasta, com README, testes e um commit de
fechamento — o histórico do Git (`git log --oneline --graph --all`, 10 tags
`v0.1` → `v1.0`) é a timeline real da construção, não só uma lista de
tarefas.

| # | Etapa | O que valida |
|---|---|---|
| 00 | [Fundação](./00-fundacao/README.md) | pré-requisitos, primeiro commit |
| 01 | [Supabase](./01-supabase/README.md) | backend base: Postgres, Auth, Storage, Realtime |
| 02 | [LocalStack](./02-localstack/README.md) | emulador AWS: S3, DynamoDB, SQS, IAM |
| 03 | [Azurite](./03-azurite/README.md) | emulador Azure: Blob, Queue Storage |
| 04 | [LocalCloud](./04-localcloud/README.md) | emulador GCP — e onde a emulação para de funcionar |
| 05 | [Integração & Customização](./05-integracao-customizacao/README.md) | Storage do Supabase → S3 real do LocalStack |
| 06 | [Sustentação](./06-sustentacao/README.md) | backup/restore, versionamento, health-check |
| 07 | [Diferenciação / IaC](./07-diferenciacao-iac/README.md) | Terraform + tflocal + Checkov |
| 08 | [Integração Final](./08-integracao-final/README.md) | suíte completa, todos os serviços simultâneos |
| 09 | [Git & CI](./GIT_WORKFLOW.md) | estratégia de branches, tags, GitHub Actions |

## Limitações conhecidas (documentadas, não escondidas)

- **LocalCloud (emulador GCP):** os emuladores de dados sobem e ficam
  saudáveis, mas o console HTTP trava sob emulação QEMU — a imagem só
  publica `arm64`, e este host é x86. Documentado em
  [`04-localcloud/README.md`](./04-localcloud/README.md) em vez de forçado
  a "passar".
- **Alta disponibilidade:** simulada via `restart: unless-stopped` e
  health checks — não é HA de verdade. HA real exigiria Kubernetes ou uma
  cloud gerenciada, fora do escopo de um lab local.
- **Checkov:** ~6 checks de hardening não-crítico falham de propósito
  (KMS, access logging, replication) — esperado para um bucket de
  laboratório, não para produção.

## Requisitos e perfis de RAM

Docker Desktop (WSL2) · PowerShell 7+ · módulo Pester 5+ · Git · 8-10 GB de
RAM (por perfil — não é preciso rodar tudo simultâneo).

| Perfil | Etapas | RAM aprox. |
|---|---|---|
| `core` | 01 (Supabase) | ~2 GB |
| `+ localstack` | + 02 | +0,5-1 GB |
| `+ azurite` | + 03 | +0,3 GB |
| `+ localcloud` | + 04 | +4 GB (`mem_limit` fixo do container) |
| `all` | 01+02+03+04 | ~7-8 GB |

## Documentação adicional

- **[COMO-TESTAR.md](./COMO-TESTAR.md)** — reprodução completa, comando a comando
- **[GIT_WORKFLOW.md](./GIT_WORKFLOW.md)** — estratégia de branches, tags e CI
- **[LINKEDIN_POST.md](./LINKEDIN_POST.md)** — write-up de divulgação do projeto

## Autor

[@RafaGarciaDev](https://github.com/RafaGarciaDev)
