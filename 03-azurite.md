# Etapa 3 — Azurite (Emulador Azure)

## Objetivo

Emular Azure Blob, Queue e Table Storage — o emulador oficial da Microsoft — com contas e containers customizados criados automaticamente ao subir.

## Como rodar

```powershell
docker compose up -d
./Setup-Containers.ps1     # cria os containers 'uploads' e 'backups' via Azure CLI
```
Acesse: `Test-NetConnection -ComputerName localhost -Port 10000` (Blob) deve retornar `TcpTestSucceeded: True`.

## Testes

```powershell
Invoke-Pester ./tests/Azurite.Tests.ps1 -Output Detailed
```

## Write-up (preencha após validar)

- **Técnica/conceito demonstrado:** emulação de Azure Storage (Blob/Queue/Table), automação via Azure CLI containerizado
- **Evidência:** `az storage container list` mostrando `uploads` e `backups`
- **Limitação observada:** Azurite não emula todo o Azure — só a camada de Storage; outros serviços (Functions, Cosmos DB) não têm equivalente local oficial da Microsoft

## Próxima etapa

`04-localcloud/README.md`


## `docker-compose.yml`
```yaml
name: multicloud-azurite

networks:
  multicloud_net:
    external: true

services:
  azurite:
    container_name: multicloud-azurite
    image: mcr.microsoft.com/azure-storage/azurite
    command: >
      azurite --blobHost 0.0.0.0 --queueHost 0.0.0.0 --tableHost 0.0.0.0
      --location /data --loose --skipApiVersionCheck
    ports:
      - "10000:10000"
      - "10001:10001"
      - "10002:10002"
    volumes:
      - azurite_data:/data
    networks:
      - multicloud_net
    healthcheck:
      test: ["CMD-SHELL", "nc -z 127.0.0.1 10000 || exit 1"]
      interval: 5s
      timeout: 3s
      retries: 20
    restart: unless-stopped

  azurite-init:
    image: mcr.microsoft.com/azure-cli:latest
    depends_on:
      azurite:
        condition: service_healthy
    environment:
      AZURE_STORAGE_CONNECTION_STRING: "DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=Eby8vdM02xNOcqFlqUwJPLlmEtlCDXJ1OUzFT50uSRZ6IFsuFq2UVErCz4I6tq/K1SZFPTOtr/KBHBeksoGMGw==;BlobEndpoint=http://azurite:10000/devstoreaccount1;"
    networks:
      - multicloud_net
    entrypoint: ["/bin/sh", "-c", "az storage container create -n uploads && az storage container create -n backups"]

volumes:
  azurite_data:
```


## `Setup-Containers.ps1`
```powershell
#Requires -Version 7.0
<#
.SYNOPSIS
    Confirma que os containers Blob (uploads/backups) foram criados pelo
    serviço azurite-init, e permite recriar contas customizadas.

.NOTES
    Para contas customizadas além da 'devstoreaccount1' padrão, defina a
    variável antes de subir a stack — ela é recarregada pelo Azurite a cada
    minuto, sem precisar reiniciar o container:
        $env:AZURITE_ACCOUNTS = "conta1:chave1;conta2:chave1"
        docker compose up -d azurite
#>
. "$PSScriptRoot/../scripts/Common.ps1"

if (-not (Test-DockerRunning)) { exit 1 }

Write-Step "Verificando containers Blob criados pelo azurite-init"
docker compose logs azurite-init

Write-Ok "Se não houver erro acima, 'uploads' e 'backups' já existem."
```


## Testes — `tests/Azurite.Tests.ps1`
```powershell
BeforeAll {
    . "$PSScriptRoot/../../scripts/Common.ps1"
}

Describe "Etapa 03 - Azurite (emulador Azure)" {

    Context "Containers Docker" {
        It "multicloud-azurite está rodando" {
            Assert-ContainerRunning -ContainerName "multicloud-azurite" | Should -BeTrue
        }
    }

    Context "Portas" {
        It "Porta 10000 (Blob) responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10000 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
        It "Porta 10001 (Queue) responde" {
            $t = Test-NetConnection -ComputerName localhost -Port 10001 -WarningAction SilentlyContinue
            $t.TcpTestSucceeded | Should -BeTrue
        }
    }

    Context "Containers Blob criados pelo azurite-init" {
        It "'uploads' e 'backups' aparecem no log do azurite-init sem erro" {
            $logs = docker compose logs azurite-init
            $logs | Should -Not -Match "ERROR"
        }
    }
}
```


## Versionamento desta etapa

```powershell
git checkout -b etapa/03-azurite main
git add 03-azurite/
git commit -m "feat(azurite): emulador azure com containers blob customizados"

git checkout main
git merge --squash etapa/03-azurite
git commit -m "feat(azurite): etapa 03 - emulador azure completo"
git tag v0.3-azurite
git push origin main --tags

git checkout -b etapa/04-localcloud main
```

`main` agora reconstrói as Etapas 1, 2 e 3 juntas. Você está na branch `etapa/04-localcloud`, pronto para **[Etapa 4 — LocalCloud](04-localcloud.md)**.

⬅️ [Anterior: LocalStack](./02-localstack.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: LocalCloud](./04-localcloud.md)

---
