# Rascunho — Post de LinkedIn

> Ajuste nomes, links e números antes de publicar. Sugestão: publique como "documento"/carrossel se tiver os screenshots das dashboards — posts com imagem/documento performam melhor que só texto.

## Imagens prontas para o carrossel (2026-08-06)

6 slides em `docs/evidencias/linkedin/`, prontos pra subir direto no LinkedIn
(formato carrossel/documento, 1080×1350, sem precisar printar nada):

1. `slide-1.png` — capa (projeto + stack)
2. `slide-2.png` — diagrama de arquitetura (integração real Storage → S3)
3. `slide-3.png` — pipeline de CI (antes 100% falhando → agora 3/3 verde)
4. `slide-4.png` — números (25/29 testes, 9 etapas, 10 tags, 3/3 CI)
5. `slide-5.png` — terminal real com o resumo da suíte completa de testes
6. `slide-6.png` — limitações documentadas + link do repositório

Ordem sugerida: suba os 6 na ordem numérica como "documento" (PDF/carrossel).
Se quiser complementar com prints ao vivo, o candidato mais forte é o
Supabase Storage → bucket `app-data` do LocalStack lado a lado (a integração
cruzada real, tema do slide 2).

---

## Versão 1 — Foco em jornada técnica

☁️ Construí um laboratório de infraestrutura multi-cloud — 100% em Docker, sem gastar um centavo em nuvem real — pra praticar (e documentar) orquestração, customização e sustentação de serviços emulados.

O que tem dentro:
🟢 Supabase (self-hosted) — Postgres, Auth, Storage, Realtime
🟠 LocalStack — emulador do ecossistema AWS (S3, DynamoDB, SQS, IAM)
🔵 Azurite — emulador oficial da Microsoft para Azure Storage
🟡 LocalCloud — emulador do Google Cloud (Firestore, Pub/Sub, BigQuery)

Fui além de "subir containers": integrei os serviços de verdade — o Storage do Supabase, por exemplo, aponta para um bucket S3 no meu próprio LocalStack. Documentei backup/restore, persistência de estado, IaC testável com Terraform + Terratest, e um pipeline de CI que valida sintaxe e lint a cada push.

Tudo orquestrado via PowerShell, com testes automatizados (Pester) validando cada etapa antes de eu documentar — e todo o histórico de build ficou registrado em commits/tags no GitHub, uma branch por etapa.

O maior aprendizado não foi nenhuma ferramenta específica, foi entender **onde a emulação local é suficiente e onde ela não substitui a nuvem real** — documentei essas limitações em cada etapa do repositório (ex.: LocalCloud é proprietário e não open-source, HA local é simulada, não real).

Repositório: [link do GitHub]

#devops #cloudengineering #docker #supabase #aws #azure #gcp #terraform #powershell #portfolio

---

## Versão 2 — Foco em resultado/aprendizado (mais curta)

Passei as últimas semanas construindo um lab que emula AWS (LocalStack), Azure (Azurite) e GCP (LocalCloud) ao redor de um backend real (Supabase self-hosted) — tudo em Docker, orquestrado via PowerShell.

O objetivo não era só "rodar containers", mas fechar o ciclo completo: subir → customizar → integrar de verdade entre os serviços → sustentar (backup/restore, monitoramento) → documentar.

Testes automatizados em PowerShell/Pester garantem que cada etapa é reproduzível — não é print de comando que "funcionou uma vez". Histórico Git com uma branch por etapa, cada uma com sua tag.

Repo aberto pra quem quiser adaptar: [link]

#cloudengineering #docker #terraform #homelab

---

## Dicas de publicação

- Vídeo curto (30-60s) mostrando o upload no Supabase Storage e o objeto aparecendo no bucket do LocalStack (a integração cruzada) costuma performar melhor que só texto.
- Marque/mencione as tecnologias específicas (Supabase, LocalStack) — times de produto às vezes curtem/comentam, o que aumenta alcance.
- Responda todos os comentários nas primeiras 2h (o algoritmo do LinkedIn favorece isso).
- Publique terça a quinta, entre 8h-10h ou 12h-13h (horário comercial Brasil).

## Fechando o projeto (fim do ciclo de branches)

```powershell
git add LINKEDIN_POST.md
git commit -m "docs(linkedin): rascunho de post de divulgacao do projeto"

git checkout main
git merge --squash etapa/10-linkedin-post
git commit -m "docs(linkedin): etapa 10 - post de divulgacao"
git tag v1.0
git push origin main --tags
```

Conferir o histórico completo do projeto, com todas as etapas visíveis:

```powershell
git log --oneline --graph --all
git tag --list
```

Projeto completo: publique o link do repositório no post acima e/ou em um artigo técnico complementar.

⬅️ [Anterior: Git & CI](./GIT_WORKFLOW.md) · 🏠 [Índice](./README.md)

---
