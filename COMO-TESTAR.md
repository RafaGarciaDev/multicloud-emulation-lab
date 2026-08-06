# Como subir e testar este projeto do zero

Guia real de reprodução — cada comando abaixo foi executado e validado nesta
máquina. Se algo aqui não bater com o que você vê, é mais provável que seja
uma mudança de versão de alguma imagem (Supabase, LocalStack, GoTrue, Kong)
do que um erro de digitação.

## 1. Pré-requisitos

| Ferramenta | Por quê | Instalação |
|---|---|---|
| Docker Desktop (WSL2) | roda todos os serviços | docker.com |
| PowerShell 7+ | todos os scripts são `.ps1` | `winget install Microsoft.PowerShell` |
| Git | clonar o repo | já deve ter |
| Módulo Pester 5+ | testes | `Install-Module -Name Pester -Force -MinimumVersion 5.0.0` (os scripts instalam sozinhos se faltar) |
| AWS CLI | falar com o LocalStack | `winget install --id Amazon.AWSCLI -e` |
| Terraform | Etapa 07 | `winget install --id Hashicorp.Terraform -e` |
| terraform-local (tflocal) | Etapa 07 | `pip install terraform-local` |

Depois de instalar algo novo, se o PowerShell não reconhecer o comando na
mesma sessão, recarregue o PATH:
```powershell
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
```

Credenciais dummy do LocalStack (obrigatórias mesmo contra o emulador):
```powershell
aws configure set aws_access_key_id test
aws configure set aws_secret_access_key test
aws configure set region us-east-1
```

`LOCALSTACK_AUTH_TOKEN`: crie uma conta free (Hobby) em app.localstack.cloud
e salve o token em `02-localstack/.env` (gitignored, nunca commitado):
```
LOCALSTACK_AUTH_TOKEN=seu-token-aqui
```

## 2. Clonar e corrigir ambiente Windows (só na primeira vez)

```powershell
git clone https://github.com/RafaGarciaDev/multicloud-emulation-lab.git
cd multicloud-emulation-lab
```

Três problemas comuns no Windows, cada um com correção de uma linha:

```powershell
# "dubious ownership" (clonou numa máquina, abriu em outra)
git config --global --add safe.directory "$(Get-Location)"

# "Filename too long" ao clonar o Supabase oficial (paths do repo deles + nome desta pasta passam de 260 chars)
git config --global core.longpaths true

# "Access denied" / "unable to write new index file"
# precisa de PowerShell como Administrador:
takeown /F "$(Get-Location)" /R /D Y
icacls "$(Get-Location)" /grant "$env:USERNAME`:(OI)(CI)F" /T
```

## 3. Subir e testar cada etapa

### Etapa 01 — Supabase
```powershell
./scripts/Start-Lab.ps1 -Stages core
./scripts/Test-Lab.ps1 -Stage supabase        # esperado: 3/3
```
Acesse http://localhost:8000 (Studio, atrás do Kong).
Se `docker compose up` reclamar de `dependency db failed to start` na
primeira subida, é falso alarme — o Postgres só demorou mais que o timeout
do healthcheck rodando as migrations. Rode `Start-Lab.ps1` de novo.

### Etapa 02 — LocalStack
```powershell
$envFile = "02-localstack/.env"
$line = Get-Content $envFile | Where-Object { $_ -match '^LOCALSTACK_AUTH_TOKEN=' }
$env:LOCALSTACK_AUTH_TOKEN = ($line -replace '^LOCALSTACK_AUTH_TOKEN=', '')
./scripts/Start-Lab.ps1 -Stages localstack
Push-Location 02-localstack; ./Setup-Seed.ps1; Pop-Location
./scripts/Test-Lab.ps1 -Stage localstack      # esperado: 4/4
```

### Etapa 03 — Azurite
```powershell
./scripts/Start-Lab.ps1 -Stages azurite
Push-Location 03-azurite; ./Setup-Containers.ps1; Pop-Location
./scripts/Test-Lab.ps1 -Stage azurite         # esperado: 4/4
```

### Etapa 04 — LocalCloud
```powershell
./scripts/Start-Lab.ps1 -Stages localcloud
./scripts/Test-Lab.ps1 -Stage localcloud
```
**Esperado:** os testes de container/dados passam; o teste do console
(`http://localhost:8090`) **falha** — limitação real documentada em
`04-localcloud/README.md` (a imagem só existe pra `arm64`; sob emulação
QEMU num host x86 o gateway HTTP trava). Não é bug, não tente "corrigir".

## 4. Etapa 05 — Integração cruzada (Storage → S3 real)

Precisa das Etapas 01 e 02 de pé. Primeiro, crie o bucket lógico no
Supabase Storage (só precisa fazer uma vez — o bucket físico já existe no
LocalStack, mas o Storage do Supabase mantém seu próprio registro):
```powershell
$envPath = "01-supabase/supabase/docker/.env"
$key = (Get-Content $envPath | Where-Object { $_ -match '^SERVICE_ROLE_KEY=' }) -replace '^SERVICE_ROLE_KEY=', ''
Invoke-RestMethod -Method Post -Uri "http://localhost:8000/storage/v1/bucket" `
    -Headers @{ Authorization = "Bearer $key" } -ContentType "application/json" `
    -Body '{"id":"app-data","name":"app-data","public":false}'
```
Depois rode o teste de integração de verdade:
```powershell
$env:SUPABASE_SERVICE_ROLE_KEY = $key
Push-Location 05-integracao-customizacao
./Test-Integration.ps1
Pop-Location
$env:CYBERLAB_ASSERT_INTEGRATION = "1"
./scripts/Test-Lab.ps1 -Stage integracao      # esperado: 5/5
```

## 5. Etapa 06 — Sustentação

```powershell
Push-Location 06-sustentacao
./Invoke-HealthCheck.ps1          # LocalCloud falha aqui tambem — esperado
./Test-BackupRestore.ps1
Pop-Location
aws --endpoint-url=http://localhost:4566 s3api put-bucket-versioning `
    --bucket app-data --versioning-configuration Status=Enabled
$env:CYBERLAB_ASSERT_BACKUP = "1"
./scripts/Test-Lab.ps1 -Stage sustentacao     # esperado: 5/6 (1 falha = LocalCloud)
```

## 6. Etapa 07 — Terraform + Checkov

```powershell
Push-Location 07-diferenciacao-iac
./Invoke-TerraformValidation.ps1
Pop-Location
./scripts/Test-Lab.ps1 -Stage diferenciacao   # esperado: 2/2
```
O Checkov vai reportar ~6 checks falhando (KMS, access logging,
replication, lifecycle, public access block, event notifications) — são
sugestões de hardening não-crítico para um bucket de laboratório, não
motivo pra falhar o pipeline.

## 7. Etapa 08 — Tudo junto, ciclo completo

```powershell
$env:LOCALSTACK_AUTH_TOKEN = "..."   # de novo, sessão nova
./scripts/Start-Lab.ps1 -Stages all
$env:CYBERLAB_ASSERT_INTEGRATION = "1"
$env:CYBERLAB_ASSERT_BACKUP = "1"
$env:CYBERLAB_FULL_CYCLE = "1"
./scripts/Test-Lab.ps1 -Stage all
```
**Resultado esperado: 25 passando, 4 falhando, 1 pulado.** As 4 falhas são
todas variações da mesma limitação do LocalCloud (etapas 04, 06 e 08) — se
aparecer qualquer outra falha, aí sim é bug de verdade.

## 8. Limpar tudo

```powershell
docker compose -f 01-supabase/supabase/docker/docker-compose.yml -f 01-supabase/docker-compose.yml down -v
docker compose -f 02-localstack/docker-compose.yml down -v
docker compose -f 03-azurite/docker-compose.yml down -v
docker compose -f 04-localcloud/docker-compose.yml down -v
```

## Referência rápida — portas usadas

| Serviço | Porta | Observação |
|---|---|---|
| Supabase (Kong) | 8000 | exige header `apikey` em toda rota |
| Postgres (Supabase) | 5433 | remapeada, 5432 é comum colidir com outro Postgres local |
| LocalStack | 4566 | + 4510-4559 |
| Azurite Blob/Queue | 10000 / 10001 | |
| LocalCloud console | 8090 | remapeada de 8080; **não funciona sob emulação x86** |

---
Gerado a partir de uma reprodução real de ponta a ponta, não de leitura de
código — cada comando acima já rodou nesta máquina com o resultado descrito.
