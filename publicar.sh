#!/usr/bin/env bash
# Publica imanto.com.br no Cloudflare Pages (projeto "imanto-site"), desde 2026-11-03.
# Uso, da raiz do Imanto-OS:  sites/imanto-site/publicar.sh [--previa]
#   sem argumento: produção (branch main → imanto.com.br)
#   --previa:      só https://previa.imanto-site.pages.dev (não mexe no domínio)
# Push no GitHub é só versionamento; quem publica é este script. Publicar é ir a público: só com o "sim" do Matheus.
set -euo pipefail
SITE="$(cd "$(dirname "$0")" && pwd)"
RAIZ="$(cd "$SITE/../.." && pwd)"
BRANCH=main; [ "${1:-}" = "--previa" ] && BRANCH=previa
set -a; source "$RAIZ/segredos/dono/cloudflare.env"; set +a
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
# Desde 2026-12-08 o site é só a home (Matheus): publica uma LISTA FECHADA de arquivos, nada além disso.
# O Cloudflare Pages troca o site inteiro a cada deploy: o que não estiver aqui sai do ar.
for f in index.html 404.html robots.txt sitemap.xml _headers \
         assets/site.css assets/site.js assets/imanto-og-2026-12.jpg \
         assets/imanto-favicon-16.png assets/imanto-favicon-32.png assets/imanto-favicon-192.png assets/imanto-favicon-512.png \
         assets/img/ilu-campo-a-16x9.webp assets/img/ilu-aurora-b-1x1.webp assets/img/matheus-nattan-2026-12b.jpg \
         logo-kit/imanto-h-cor-claro.svg logo-kit/imanto-h-branco.svg; do
  mkdir -p "$TMP/$(dirname "$f")"; cp "$SITE/$f" "$TMP/$f"
done
npx -y wrangler@4 pages deploy "$TMP" --project-name imanto-site --branch "$BRANCH" --commit-dirty=true
