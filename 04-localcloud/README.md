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

## Como rodar

```powershell
docker compose up -d
```
Acesse: http://localhost:8080 (console de saúde)

## Testes

```powershell
Invoke-Pester ./tests/LocalCloud.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** emulação de ecossistema GCP (Firestore, Pub/Sub, BigQuery via DuckDB), zero code changes via variáveis de ambiente do SDK
- **Evidência:** `gcloud storage ls gs://` apontando para o LocalCloud + print do console
- **Limitação observada:** produto proprietário, não open-source (ver seção acima); recursos de compute (GKE, Cloud Run) são opt-in e não cobertos neste lab

## Próxima etapa

`05-integracao-customizacao/README.md`

⬅️ [Anterior: Azurite](../03-azurite/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: Integração & Customização](../05-integracao-customizacao/README.md)

---
