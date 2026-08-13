#!/usr/bin/env bash
# Prova ponta a ponta do ao vivo por RTSP: chama a API como o frontend chama e depois
# baixa bytes da URL de saida -- a mesma que o navegador usa. Sem bytes, nao ha video.
#
#   bash infra/testar-ao-vivo.sh [ids...]      (padrao: 41 42 43)
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GW="${GW:-http://127.0.0.1:8080}"
Z="${Z:-http://127.0.0.1:8092/index/api}"
ZS="${ZS:-hxkj_zlm}"
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT
IDS=("${@:-}")
[ -z "${IDS[0]}" ] && IDS=(41 42 43)

sql() { docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; $1" 2>/dev/null | grep -v Warning | tr -d '\r'; }

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }

echo "== limpando proxies anteriores"
for id in "${IDS[@]}"; do
  C="$(sql "SELECT device_code FROM qs_device WHERE id=$id;")"
  curl -s -m 10 -G "$Z/delStreamProxy" --data-urlencode "secret=$ZS" \
       --data-urlencode "key=__defaultVhost__/rtsp/$C" >/dev/null
done

echo "== reproduzindo"
for id in "${IDS[@]}"; do
  sql "SELECT device_code, live_address FROM qs_device WHERE id=$id;" > "$D/row"
  C="$(cut -f1 "$D/row")"; A="$(cut -f2 "$D/row")"
  # rtp_type=0 e TCP no addStreamProxy do ZLM. UDP (1) nao volta para dentro do
  # container -- foi a causa de "收流超时" (ver BUGS-ENCONTRADOS B-023).
  "$PY" -c "import json,sys; print(json.dumps({'deviceId':int(sys.argv[1]),'app':'rtsp','stream':sys.argv[2],'url':sys.argv[3],'enable_audio':False,'enable_mp4':False,'rtp_type':'0','timeOut':10}))" \
    "$id" "$C" "$A" > "$D/p.json"
  curl -s -m 60 -X POST "$GW/zlm/streamPullPlay" -H "Authorization: Bearer $TOKEN" \
       -H 'Content-Type: application/json' --data-binary @"$D/p.json" > "$D/r$id.json"
  printf -- '-- id=%s ' "$id"
  "$PY" -c "
import json, sys
p = sys.argv[1]
try:
    d = json.load(open(p))
except Exception:
    print('resposta vazia ou nao-JSON'); sys.exit()
print('code=%s %s' % (d.get('code'), d.get('msg') or ''))
dd = d.get('data') or {}
for k in ('flv', 'ws_flv', 'hls'):
    if dd.get(k):
        print('   %-7s %s' % (k, dd[k]))
if dd.get('flv'):
    open(sys.argv[2], 'w').write(dd['flv'])
" "$D/r$id.json" "$D/u$id"
done

echo
echo "== bytes de video na URL que o navegador consome (8s por stream)"
for id in "${IDS[@]}"; do
  if [ ! -f "$D/u$id" ]; then printf '  id=%-4s sem URL de saida\n' "$id"; continue; fi
  U="$(cat "$D/u$id")"
  n="$(curl -s -m 8 --max-filesize 400000 "$U" 2>/dev/null | wc -c | tr -d ' ')"
  if [ "${n:-0}" -gt 10000 ]; then r=OK; else r=FALHOU; fi
  printf '  id=%-4s %-8s %s bytes\n' "$id" "$r" "$n"
done

echo
echo "== o que o ZLM tem publicado"
curl -s -m 15 "$Z/getMediaList?secret=$ZS" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
vis = set()
for m in d.get('data') or []:
    k = (m.get('app'), m.get('stream'))
    if k in vis: continue
    vis.add(k)
    tr = m.get('tracks') or []
    v = next((t for t in tr if t.get('codec_type') == 0), {})
    print('   %s/%s  %sx%s fps=%s %s' % (m.get('app'), m.get('stream'),
          v.get('width','?'), v.get('height','?'), v.get('fps','?'), v.get('codec_id_name','-')))
if not vis: print('   (nenhum stream ativo)')"
