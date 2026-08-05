# Etapa 4 — LocalCloud (Emulador GCP)

## Objetivo

Completar a cobertura AWS + Azure + GCP + backend genérico com o quarto provedor: Google Cloud, via LocalCloud (20+ serviços num único container).

## ⚠️ Honestidade técnica: LocalCloud não é open-source

O LocalCloud é **proprietário**, distribuído como imagem Docker fechada (`jaysen2apache/localcloud`). O modelo de licenciamento oficial:

- ✅ Permitido: projetos pessoais, aprendizado, avaliação, testes não-comerciais, pesquisa acadêmica
- ❌ Não permitido: uso comercial (mesmo interno), uso em produção, redistribuição embutida em outro produto
- O binário tem um "license gate" embutido, **atualmente desativado** — não pede chave/registro para rodar
- Para uso comercial: `licensing@localcloud.dev`

Para este lab de portfólio (estudo/demonstração), o uso está dentro do permitido — mas documente essa limitação no README principal para não passar a impressão de que é OSS livre.

**Nota de arquitetura:** a imagem `jaysen2apache/localcloud` só publica manifest para `linux/arm64` (nenhum build `amd64`, confirmado via `docker manifest inspect`). Em host Windows/Intel ela roda via emulação QEMU (`platform: linux/arm64` no compose).

**Limitação real encontrada (2026-08-04):** sob emulação QEMU, os emuladores de dados (Postgres, BigQuery, Firestore, Pub/Sub, Spanner, Bigtable, fake-gcs-server) sobem e ficam `RUNNING` establemente no supervisor interno. Mas o gateway HTTP principal (Armeria/Netty, a porta 8080/console que os testes desta etapa validam) não consegue manter um socket de escuta estável — o log mostra `io.netty.channel.ChannelException: setsockopt() failed: Protocol not available`, um erro clássico de chamadas de socket nativas do Netty que não são suportadas pela camada de tradução de instruções do QEMU (ARM64 emulado sobre CPU x86). Em ~20 minutos de logs, apenas uma requisição HTTP foi respondida com sucesso (200), sem nunca estabilizar num `LISTEN` consistente — não é bug do scaffold nem algo corrigível via configuração do compose, é uma incompatibilidade de fundo entre esse binário fechado e a emulação de CPU.

## Como rodar

```powershell
docker compose up -d
```
Acesse: http://localhost:8090 (console de saúde — porta 8080 remapeada para 8090 no host para evitar conflito com outros labs)

## Testes

```powershell
Invoke-Pester ./tests/LocalCloud.Tests.ps1 -Output Detailed
```

## Write-up

- **Técnica/conceito demonstrado:** emulação de ecossistema GCP (Firestore, Pub/Sub, BigQuery via DuckDB, Spanner, Bigtable, Cloud Storage), zero code changes via variáveis de ambiente do SDK
- **Status real (validado 2026-08-04):** os emuladores de dados (Postgres interno, BigQuery, Firestore, Pub/Sub, Spanner, Bigtable, GCS) sobem e ficam saudáveis. O gateway HTTP/console (porta 8080) e o `valkey` (Memorystore/Redis) não — ver limitações abaixo. `gcloud storage ls gs://` não foi validado por depender do gateway.
- **Limitação observada 1:** produto proprietário, não open-source (ver seção acima); recursos de compute (GKE, Cloud Run) são opt-in e não cobertos neste lab
- **Limitação observada 2:** imagem só existe para `arm64`; sob emulação QEMU neste host x86, o gateway HTTP principal tem instabilidade de rede nativa (`setsockopt() failed: Protocol not available` no Netty) e o `valkey` se recusa a iniciar por um safeguard de kernel (`ARM64-COW-BUG`) que dispara mesmo emulado — ambos sintomas de rodar um binário ARM64 fechado via tradução de CPU, não bugs do scaffold

## Próxima etapa

`05-integracao-customizacao/README.md`

⬅️ [Anterior: Azurite](../03-azurite/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Integração & Customização](../05-integracao-customizacao/README.md)

---
