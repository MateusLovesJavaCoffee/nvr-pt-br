#!/usr/bin/env bash
# Prepara o teste de mosaico com 25 cameras para demonstracao ao cliente.
#
#   bash infra/preparar-teste-mosaico.sh
#
# Sobe os streams das 25 cameras do grupo TESTE MOSAICO 25 e imprime, no final, o JSON do
# layout para colar no navegador (localStorage, chave live-layout-config).
#
# A composicao e HIBRIDA de proposito, por medicao e nao por preferencia:
#   gravadores LOCAIS  -> SDK  (entrega mais streams simultaneos, e da PTZ)
#   DVRs por DDNS      -> RTSP (o SDK loga mas nao entrega midia atravessando NAT)
# Ver RELATORIO-MOSAICO-25.md.
#
# Nenhum gravador entrega 25 sozinho: cada um tem teto proprio de sessoes. Por isso o grupo
# pega um pouco de cada.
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
GRUPO="${GRUPO:-11010101002157000099}"
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }
sql() { docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; $1" 2>/dev/null | grep -v Warning | tr -d '\r'; }

echo "== grupo TESTE MOSAICO 25"
sql "SELECT CONCAT('  ', COUNT(*), ' cameras no grupo') FROM qs_device WHERE gb_business_group_id='$GRUPO';"

echo "== subindo os streams"
sql "SELECT id, device_code, type, COALESCE(live_address,'') FROM qs_device WHERE gb_business_group_id='$GRUPO' ORDER BY id;" > "$D/dev.tsv"
while IFS=$'\t' read -r id code tipo addr; do
  if [ "$tipo" = "1" ]; then
    curl -s -m 50 -X POST "$GW/zlm/streamPullPlay" -H "Authorization: Bearer $TOKEN" \
      -H 'Content-Type: application/json' \
      -d "{\"deviceId\":$id,\"app\":\"rtsp\",\"stream\":\"$code\",\"url\":\"$addr\",\"enable_audio\":false,\"enable_mp4\":false,\"rtp_type\":\"0\",\"timeOut\":15}" >/dev/null &
  else
    app=dahua; [ "$tipo" = "7" ] && app=haikang
    curl -s -m 50 -X POST "$GW/zlm/rtpPlay" -H "Authorization: Bearer $TOKEN" \
      -H 'Content-Type: application/json' \
      -d "{\"app\":\"$app\",\"streamId\":\"$code\",\"tcpMode\":\"0\",\"type\":\"$tipo\",\"id\":$id}" >/dev/null &
  fi
  # limita a concorrencia: pedir tudo de uma vez faz os gravadores recusarem sessao
  while [ "$(jobs -r | wc -l)" -ge 6 ]; do sleep 1; done
done < "$D/dev.tsv"
wait
sleep 25

echo "== publicados"
curl -s -m 15 "$Z/getMediaList?secret=$ZS" > "$D/ml.json"
"$PY" - "$D" <<'PY'
import json, sys, collections
d = sys.argv[1]
v = {}
for m in json.load(open(d + '/ml.json')).get('data') or []:
    k = m.get('stream')
    if k in v: continue
    tr = m.get('tracks') or []
    x = next((t for t in tr if t.get('codec_type') == 0), {})
    v[k] = (m.get('app'), x.get('width'), x.get('height'), x.get('fps'))
print('  total: %d streams' % len(v))
for a, q in sorted(collections.Counter(a for a, *_ in v.values()).items()):
    print('    %-10s %d' % (a, q))
f = [x[3] for x in v.values() if x[3]]
if f:
    print('  fps: min=%.0f media=%.1f max=%.0f' % (min(f), sum(f) / len(f), max(f)))
PY

echo
echo "== layout para o navegador"
sql "SELECT device_code, id, device_name, type FROM qs_device;" > "$D/map.tsv"
"$PY" - "$D" <<'PY' > "$D/layout.json"
import json, sys
d = sys.argv[1]
pub = {m.get('stream') for m in json.load(open(d + '/ml.json')).get('data') or []}
mapa = {}
for l in open(d + '/map.tsv', encoding='utf-8'):
    p = l.rstrip('\n').split('\t')
    if len(p) >= 4:
        mapa[p[0]] = {'id': int(p[1]), 'deviceName': p[2], 'type': p[3]}
sel = [mapa[s] for s in sorted(pub) if s in mapa][:25]
n = 25
print(json.dumps({'spiltIndex': 6, 'videoUrl': [''] * n, 'videoTip': [''] * n,
                  'enableAudio': [''] * n,
                  'deviceRows': sel + [None] * max(0, n - len(sel))}))
PY
cp "$D/layout.json" "$WS/layout-teste25.json"
echo "  gravado em layout-teste25.json"
echo
echo "  Para aplicar: abra http://<host> , F12 -> Console, e cole:"
echo
echo "    localStorage.setItem('live-layout-config', $(cat "$D/layout.json" | "$PY" -c "import json,sys; print(json.dumps(sys.stdin.read().strip()))"))"
echo
echo "  Depois: Mosaico -> Restaurar layout"
