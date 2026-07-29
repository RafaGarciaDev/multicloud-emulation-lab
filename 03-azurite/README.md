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

⬅️ [Anterior: LocalStack](../02-localstack/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: LocalCloud](../04-localcloud/README.md)

---
