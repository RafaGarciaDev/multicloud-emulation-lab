# Git & CI — Versionando o MultiCloud Emulation Lab

## Estratégia de commits

Cada etapa vira 1 branch de trabalho + 1 commit squash na `main` + 1 tag — o mesmo padrão que você já vem repetindo desde a Etapa 1 (cada `.md` traz sua seção `## Versionamento desta etapa` com o bloco pronto):

```powershell
git checkout -b etapa/01-supabase
# ... implementa, testa (Invoke-Pester ./01-supabase/tests) ...
git add 01-supabase/
git commit -m "feat(supabase): sobe backend base self-hosted"
git checkout main
git merge --squash etapa/01-supabase
git commit -m "feat(supabase): etapa 01 - backend base completo"
git tag v0.1-supabase
git push origin main --tags
```

Isso significa que **cada branch nasce de um `main` já reconstruído com tudo que veio antes** — nunca de um estado parcial. Ao terminar uma etapa e mesclar, você não perde nada do que já validou; a próxima etapa começa "em cima" do trabalho anterior.

## Tags de cada etapa (histórico completo)

| Tag | Etapa |
|---|---|
| `v0.1-supabase` | 01 — Supabase |
| `v0.2-localstack` | 02 — LocalStack |
| `v0.3-azurite` | 03 — Azurite |
| `v0.4-localcloud` | 04 — LocalCloud |
| `v0.5-integracao` | 05 — Integração & Customização |
| `v0.6-sustentacao` | 06 — Sustentação |
| `v0.7-diferenciacao` | 07 — Diferenciação / IaC |
| `v0.8-integracao-final` | 08 — Integração Final |
| `v0.9-git` | 09 — este documento |
| `v1.0` | 10 — projeto completo, pronto para publicar |

No fim, o histórico de commits **é** a timeline do projeto — mostre isso na entrevista (`git log --oneline --graph --all`).

## `.gitignore`

```text
# Segredos e configs locais
.env
*.env
**/certs/
**/secrets/
supabase/docker/.env

# Dados persistentes de containers (não versionar dados de runtime)
**/data/
**/volumes/
*.log
backups/*.sql

# Repos clonados por script (ex.: supabase oficial)
01-supabase/supabase/

# Terraform
**/.terraform/
*.tfstate
*.tfstate.backup

# PowerShell
*.ps1xml.bak

# SO / editor
.DS_Store
Thumbs.db
.vscode/
.idea/

# Resultados de testes
TestResults/
*.trx
```

## `.github/workflows/test-lab.yml`

CI não sobe o lab inteiro (o runner gratuito do GitHub Actions não comporta Supabase + LocalStack + Azurite + LocalCloud simultâneos com folga de RAM), mas valida sintaxe dos compose files e lint dos scripts PowerShell a cada push — sinal de qualidade de engenharia pro portfólio, mesmo sem execução completa em CI.

```yaml
name: Validação estática do lab

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  validate-compose:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Validar sintaxe de todos os docker-compose.yml
        run: |
          for f in $(find . -name "docker-compose.yml"); do
            echo "Validando $f"
            docker compose -f "$f" config -q || exit 1
          done

  validate-powershell:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Instalar PSScriptAnalyzer
        shell: pwsh
        run: Install-Module -Name PSScriptAnalyzer -Force -Scope CurrentUser
      - name: Rodar lint em todos os scripts .ps1
        shell: pwsh
        run: |
          $results = Get-ChildItem -Recurse -Filter "*.ps1" | ForEach-Object {
            Invoke-ScriptAnalyzer -Path $_.FullName -Severity Error
          }
          if ($results) {
            $results | Format-Table -AutoSize
            throw "PSScriptAnalyzer encontrou erros."
          }

  validate-terraform:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
      - name: terraform fmt -check
        run: terraform -chdir=07-diferenciacao-iac/infra fmt -check
      - name: terraform validate
        run: |
          terraform -chdir=07-diferenciacao-iac/infra init -backend=false
          terraform -chdir=07-diferenciacao-iac/infra validate
```

## Estrutura final de pastas esperada

```
multicloud-emulation-lab/
├── README.md
├── .gitignore
├── LINKEDIN_POST.md
├── scripts/                        (Common.ps1, Start-Lab.ps1, Stop-Lab.ps1, Test-Lab.ps1)
├── 00-fundacao/
├── 01-supabase/                    (docker-compose.yml, Deploy.ps1, tests/)
├── 02-localstack/                  (docker-compose.yml, init/, Deploy.ps1, Setup-Seed.ps1, tests/)
├── 03-azurite/
├── 04-localcloud/
├── 05-integracao-customizacao/
├── 06-sustentacao/
├── 07-diferenciacao-iac/           (infra/ com Terraform)
├── 08-integracao-final/
└── .github/workflows/test-lab.yml
```

## Fechando esta etapa e liberando a Etapa 10 (final)

```powershell
git checkout -b etapa/09-git-workflow main
git add 09-git-workflow.md .gitignore .github/
git commit -m "docs(git): estrategia de branches, tags e pipeline de ci"

git checkout main
git merge --squash etapa/09-git-workflow
git commit -m "docs(git): etapa 09 - versionamento e ci documentados"
git tag v0.9-git
git push origin main --tags

git checkout -b etapa/10-linkedin-post main
```

`main` reconstrói o lab completo, incluindo sua própria estratégia de versionamento documentada. Você está na branch `etapa/10-linkedin-post`, a última do projeto — continue em **[Post de LinkedIn](10-linkedin-post.md)**.

⬅️ [Anterior: Integração Final](./08-integracao-final.md) · 🏠 [Índice](./00-INDICE.md) · ➡️ [Próximo: Post LinkedIn](./10-linkedin-post.md)

---
