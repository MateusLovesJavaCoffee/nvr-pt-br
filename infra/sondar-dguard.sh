#!/usr/bin/env bash
# Descobre quais canais de cada DVR da planilha Dguard tem camera de verdade.
#
#   bash infra/sondar-dguard.sh [canais]     # padrao: 1..16
#
# POR QUE SONDAR: o gravador responde HTTP 200 para canal vazio, devolvendo o logo.png do
# ZLMediaKit (exatos 47255 bytes) em vez de um quadro. Confiar no codigo HTTP faz cadastrar
# canal morto -- aconteceu com o NVR Hikvision, que tem 16 posicoes e so 9 com camera.
#
# Resultado vai para infra/canais-dguard.json, consumido por infra/cadastrar-dguard.sh.
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
Z="${Z:-http://127.0.0.1:8092/index/api}"
ZS="${ZS:-hxkj_zlm}"
CANAIS="${1:-$(seq 1 16)}"
PLACEHOLDER=47255   # tamanho do www/logo.png do ZLM: resposta de falha

"$PY" - "$WS" <<'PY' > /tmp/dguard-lista.tsv
import json, sys, urllib.parse
ws = sys.argv[1]
for d in json.load(open(ws + '/infra/dispositivos-dguard.json')):
    if not d['rtsp']:
        continue
    u = urllib.parse.quote(d['usuario'], safe='')
    s = urllib.parse.quote(d['senha'], safe='')
    print('\t'.join([d['conta'], d['host'], d['rtsp'], u, s, d['modelo']]))
PY

echo "== sondando (placeholder = $PLACEHOLDER bytes = canal vazio)"
: > /tmp/dguard-canais.tsv
while IFS=$'\t' read -r conta host rtsp user senha modelo; do
  printf '  %-6s %-30s %s\n' "$conta" "$host" "$modelo"
  achados=""
  for c in $CANAIS; do
    U="rtsp://${user}:${senha}@${host}:${rtsp}/cam/realmonitor?channel=${c}&subtype=0"
    cod="$(curl -s -m 25 -G "$Z/getSnap" --data-urlencode "secret=$ZS" --data-urlencode "url=$U" \
           --data-urlencode "timeout_sec=15" --data-urlencode "expire_sec=1" \
           -o /tmp/p.jpg -w '%{http_code}')"
    t="$(wc -c < /tmp/p.jpg 2>/dev/null | tr -d ' ')"
    if [ "$cod" = "200" ] && [ "${t:-0}" -gt 2048 ] && [ "${t:-0}" != "$PLACEHOLDER" ]; then
      printf '    canal %-3s camera real (%s bytes)\n' "$c" "$t"
      achados="$achados $c"
      printf '%s\t%s\n' "$conta" "$c" >> /tmp/dguard-canais.tsv
    fi
  done
  [ -z "$achados" ] && echo "    nenhum canal respondeu"
done < /tmp/dguard-lista.tsv

echo
echo "== resumo"
"$PY" - <<'PY'
import collections
try:
    linhas = [l.split('\t') for l in open('/tmp/dguard-canais.tsv') if l.strip()]
except FileNotFoundError:
    linhas = []
por = collections.defaultdict(list)
for conta, c in linhas:
    por[conta].append(int(c))
import json
json.dump({k: sorted(v) for k, v in por.items()}, open('/tmp/canais-dguard.json', 'w'), indent=1)
for k, v in por.items():
    print('  %-6s %d canais: %s' % (k, len(v), ' '.join(str(x) for x in sorted(v))))
print('  TOTAL de canais com camera: %d' % sum(len(v) for v in por.values()))
PY
cp /tmp/canais-dguard.json "$WS/infra/canais-dguard.json" 2>/dev/null || true
