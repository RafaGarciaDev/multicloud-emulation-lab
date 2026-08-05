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


## `docker-compose.yml`
```yaml
name: multicloud-localcloud

networks:
  multicloud_net:
    external: true

services:
  localcloud:
    container_name: multicloud-localcloud
    image: jaysen2apache/localcloud
    mem_limit: 4g
    ports:
      - "8080:8080"    # console + várias APIs REST/gRPC
      - "4443:4443"    # Cloud Storage
      - "8085:8085"    # Pub/Sub
      - "8086:8086"    # Firestore
      - "8087:8087"    # Bigtable
      - "9010:9010"    # Spanner gRPC
      - "9050:9050"    # BigQuery REST
      - "6379:6379"    # Memorystore/Redis
    volumes:
      - localcloud_data:/var/lib/localcloud
    networks:
      - multicloud_net
    healthcheck:
      test: ["CMD-SHELL", "curl -sf http://localhost:8080/_localcloud/env?format=shell || exit 1"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 15s
    restart: unless-stopped

volumes:
  localcloud_data:
```


## `Connect-LocalCloudEnv.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Exporta as variáveis de ambiente do SDK do Google Cloud para a sessão
    PowerShell atual, apontando para o LocalCloud.
#>
. "$PSScriptRoot/../scripts/Common.ps1"

Write-Step "Lendo variáveis de ambiente do LocalCloud"
$envJson = Invoke-RestMethod "http://localhost:8080/_localcloud/env?format=json"
foreach ($prop in $envJson.PSObject.Properties) {
    Set-Item -Path "Env:$($prop.Name)" -Value $prop.Value
}

Write-Ok "Variáveis do SDK GCP exportadas para esta sessão. Teste com: gcloud storage ls gs://"
```


## Testes — `tests/LocalCloud.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 04 - LocalCloud (emulador GCP)" {

    Context "Containers" {
        It "multicloud-localcloud está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-localcloud" | Should -BeTrue
        }
    }

    Context "Serviço" {
        It "Console de saúde responde em http://localhost:8080" {
            Wait-ForHttp -Url "http://localhost:8080" -TimeoutSeconds 30 | Should -BeTrue
        }
    }

    Context "SDK GCP (rode após Connect-LocalCloudEnv.ps1)" {
        It "gcloud storage ls funciona apontando para o LocalCloud" -Skip:(-not $env:STORAGE_EMULATOR_HOST) {
            $result = gcloud storage ls gs:// 2>$null
            $LASTEXITCODE | Should -Be 0
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/04-localcloud main
git add 04-localcloud/
git commit -m "feat(localcloud): adiciona quarto provedor (GCP) ao lab"

git checkout main
git merge --squash etapa/04-localcloud
git commit -m "feat(localcloud): etapa 04 - emulador gcp completo"
git tag v0.4-localcloud
git push origin main --tags

git checkout -b etapa/05-integracao-customizacao main
```

`main` agora reconstrói as quatro etapas de infraestrutura (Supabase, LocalStack, Azurite, LocalCloud) juntas. Você está na branch `etapa/05-integracao-customizacao`, pronto para **[Etapa 5 — Integração & Customização](05-integracao-customizacao.md)**.

⬅️ [Anterior: Azurite](./03-azurite.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Integração & Customização](./05-integracao-customizacao.md)

---
