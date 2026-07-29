# Etapa 0 — Fundação

Antes de tocar em qualquer `docker-compose.yml`, deixe o ambiente pronto.

## Checklist

- [ ] Instalar **Docker Desktop** com backend WSL2 (Windows) — reinicie após instalar.
- [ ] Confirmar: `docker --version` e `docker compose version` no PowerShell.
- [ ] Instalar **PowerShell 7+**: `winget install --id Microsoft.PowerShell --source winget`
- [ ] Instalar **Pester 5**: `Install-Module -Name Pester -Force -SkipPublisherCheck -MinimumVersion 5.0.0`
- [ ] Instalar **Git**: `winget install --id Git.Git`
- [ ] Instalar **AWS CLI** (usada para falar com o LocalStack): `winget install --id Amazon.AWSCLI`
- [ ] Configurar Docker Desktop → Settings → Resources: pelo menos **8-10 GB de RAM** alocados pro WSL2 (deixe 2-4 GB pro Windows host).
- [ ] Criar repositório vazio no GitHub (ex.: `multicloud-emulation-lab`), **não** inicialize com README (o nosso já existe).

## Inicializando o git localmente

```powershell
cd multicloud-emulation-lab
git init
git add README.md .gitignore scripts/
git commit -m "chore: estrutura inicial do MultiCloud Emulation Lab"
git branch -M main
git remote add origin https://github.com/<seu-usuario>/multicloud-emulation-lab.git
git push -u origin main
```

## Estratégia de branches (resumo — detalhe completo na Etapa 9)

Cada etapa deste índice vira **uma branch própria**, terminada com squash-merge em `main` e uma tag. O padrão é sempre o mesmo:

```powershell
git checkout -b etapa/01-supabase
# ... implementa a etapa, roda os testes Pester dela ...
git add 01-supabase/
git commit -m "feat(supabase): sobe backend base self-hosted"
git checkout main
git merge --squash etapa/01-supabase
git commit -m "feat(supabase): etapa 01 - backend base completo"
git tag v0.1-supabase
git push origin main --tags
```

Isso significa que, ao terminar uma etapa, **`main` já contém tudo reconstruído até aquele ponto** — a próxima branch nasce de um `main` atualizado, então você nunca perde contexto entre uma etapa e outra. Veja a lista completa de branches/tags na [Etapa 9](../GIT_WORKFLOW.md).

## Por que PowerShell e não Bash/Python?

Todos os scripts de orquestração (`Start-Lab.ps1`, `Test-Lab.ps1`, scripts de setup de cada etapa) são em PowerShell — isso demonstra no portfólio capacidade de automação em ambiente Windows, além de integrar bem com Pester (framework de testes nativo do ecossistema PowerShell). Os comandos que rodam *dentro* dos containers Linux (awslocal, psql, az) continuam em bash/shell — isso é normal e não muda mesmo operando o host inteiro via PowerShell.

## Próxima etapa

Vá para `01-supabase/README.md`.

🏠 [Índice](../README.md) · ➡️ [Próximo: Supabase](../01-supabase/README.md)

---
