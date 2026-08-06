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

## Write-up

- **Técnica/conceito demonstrado:** emulação de Azure Storage (Blob/Queue), automação via Azure CLI containerizado
- **Evidência (validado 2026-08-04/06):** 4/4 testes Pester passando — Blob (`:10000`) e Queue (`:10001`) respondendo, containers `uploads`/`backups` confirmados
- **Bug real corrigido** (achado só ao rodar a suíte completa da Etapa 08, não na validação isolada original): o teste que confirma `uploads`/`backups` checava apenas a ausência da palavra "ERROR" no `docker compose logs azurite-init` — comando que nem rodava direito fora da pasta da etapa (sem contexto de compose válido) e, mesmo rodando, nunca teria validado de fato que os containers existem. Trocado por uma consulta real via Azure CLI (`az storage container list`) contra o próprio Azurite.
- **Limitação observada:** Azurite não emula todo o Azure — só a camada de Storage; outros serviços (Functions, Cosmos DB) não têm equivalente local oficial da Microsoft

## Próxima etapa

`04-localcloud/README.md`

⬅️ [Anterior: LocalStack](../02-localstack/README.md) · 🏠 [Índice](../README.md) · ➡️ [Próximo: LocalCloud](../04-localcloud/README.md)

---
