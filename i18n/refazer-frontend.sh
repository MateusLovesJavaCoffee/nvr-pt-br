#!/usr/bin/env bash
# Reconstroi o frontend traduzido a partir do commit original, de forma reproduzivel.
#
#   bash i18n/refazer-frontend.sh
#
# Etapas:
#   1. restaura src/ e a raiz ao commit original (d504f25)
#   2. aplica a traducao (i18n/aplicar-traducao.py --alvo frontend)
#   3. reaplica as edicoes manuais (locale do moment, stack de fontes, import do pt-br.scss)
#   4. reaplica os ajustes de layout (label-width, largura de coluna, tooltip de overflow)
#
# pt-br.scss e variables.module.scss NAO sao restaurados: sao contribuicao nossa.
set -euo pipefail
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FE="$WS/ruoyi-qs-nvr-ui"
ORIG="${ORIG:-d504f25}"
PTBR_BAK="$(mktemp)"
cp "$FE/src/assets/styles/pt-br.scss" "$PTBR_BAK"

echo "== 1. restaurando frontend ao commit $ORIG"
cd "$FE"
git checkout "$ORIG" -- src index.html package.json vite vite.config.ts
# pt-br.scss e contribuicao nossa: preservado antes e devolvido depois do checkout
cp "$PTBR_BAK" src/assets/styles/pt-br.scss

echo "== 2. aplicando traducao"
cd "$WS/i18n"
python aplicar-traducao.py --alvo frontend | grep -E "dicionario|alterados|runs trad"

echo "== 3. reaplicando edicoes manuais"
cd "$FE"
python "$WS/i18n/edicoes-manuais.py"

echo "== 4. ajustes de layout pt-BR"
python "$WS/i18n/layout-ptbr.py"

echo "== 4b. polimento de strings sanduiche (ordem chinesa remanescente)"
python "$WS/i18n/polir-ptbr.py"

echo "== 5. verificacao CJK"
cd "$FE"
if LC_ALL=C.UTF-8 grep -rlP '[\x{4e00}-\x{9fff}]' src/ | grep -vE '\.(png|jpg|jpeg|gif|woff2|woff|ttf|ico)$'; then
  echo "!! CJK residual em codigo (acima)"; exit 1
else
  echo "OK: zero CJK em codigo de UI"
fi
