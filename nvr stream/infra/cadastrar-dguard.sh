#!/usr/bin/env bash
# Cadastra os canais dos DVRs da planilha Dguard, usando o resultado da sondagem.
#
#   bash infra/sondar-dguard.sh      # descobre quais canais tem camera
#   bash infra/cadastrar-dguard.sh   # cadastra os encontrados
#
# Fonte de dados: infra/dispositivos-dguard.json (extraido da planilha) e
# infra/canais-dguard.json (resultado da sondagem). Cadastra so canal com camera
# confirmada -- gravador responde HTTP 200 com o logo do ZLM para canal vazio.
#
# Sao DVRs remotos, alcançados por DDNS pela internet. Ficam como tipo 1 (RTSP) porque e o
# que esta comprovado; a porta de servico do SDK tambem esta aberta em todos, se depois
# quiser a via nativa.
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GW="${GW:-http://127.0.0.1:8080}"

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT

# chave de idempotencia: host + canal (o nome pode ser trocado depois; ver B-039)
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=500" -H "Authorization: Bearer $TOKEN" \
  | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
for r in d.get('rows') or []:
    if r.get('ipAddress') and r.get('channel') is not None:
        print('%s|%s' % (r['ipAddress'], r['channel']))" > "$D/chaves"

"$PY" - "$WS" "$D" <<'PY' > "$D/plano.tsv"
import json, sys, urllib.parse
ws, d = sys.argv[1], sys.argv[2]
devs = {x['conta']: x for x in json.load(open(ws + '/infra/dispositivos-dguard.json'))}
canais = json.load(open(ws + '/infra/canais-dguard.json'))
ja = set(l.strip() for l in open(d + '/chaves'))
for conta, lista in canais.items():
    dv = devs.get(conta)
    if not dv:
        continue
    for c in lista:
        if '%s|%s' % (dv['host'], c) in ja:
            continue
        u = urllib.parse.quote(dv['usuario'], safe='')
        s = urllib.parse.quote(dv['senha'], safe='')
        url = 'rtsp://%s:%s@%s:%s/cam/realmonitor?channel=%s&subtype=0' % (u, s, dv['host'], dv['rtsp'], c)
        nome = '%s CH%02d' % (conta.upper(), c)
        print('\t'.join([nome, dv['host'], dv['rtsp'], dv['usuario'], dv['senha'], str(c), url]))
PY

total="$(wc -l < "$D/plano.tsv" | tr -d ' ')"
echo "== a cadastrar: $total canais"
ok=0; erro=0
while IFS=$'\t' read -r nome host rtsp user senha canal url; do
  "$PY" -c "
import json, sys
print(json.dumps({
    'deviceName': sys.argv[1], 'ipAddress': sys.argv[2],
    'port': int(sys.argv[3]), 'rtspPort': int(sys.argv[3]),
    'userName': sys.argv[4], 'password': sys.argv[5],
    'liveAddress': sys.argv[7], 'channel': int(sys.argv[6]),
    'type': '1', 'streamType': '1', 'protocol': 'TCP', 'streamMode': 'TCP-PASSIVE',
    'onlineType': '1', 'status': 'ENABLE', 'enableAudio': '0', 'enableMp4': '0',
    'enableDisableNoneReader': '0', 'onvifAuth': '1',
}))" "$nome" "$host" "$rtsp" "$user" "$senha" "$canal" "$url" > "$D/dev.json"
  r="$(curl -s -m 30 -X POST "$GW/qs/device" -H "Authorization: Bearer $TOKEN" \
       -H 'Content-Type: application/json' --data-binary @"$D/dev.json" \
       | "$PY" -c "
import sys, json
try: print(json.load(sys.stdin).get('code'))
except Exception: print('erro')")"
  if [ "$r" = "200" ]; then ok=$((ok + 1)); else erro=$((erro + 1)); printf '  %s -> %s\n' "$nome" "$r"; fi
done < "$D/plano.tsv"
echo "  cadastrados: $ok | falhas: $erro"

echo
echo "== total por equipamento"
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=500" -H "Authorization: Bearer $TOKEN" \
  | "$PY" -c "
import sys, json
from collections import Counter
d = json.load(sys.stdin)
c = Counter(r.get('ipAddress') for r in (d.get('rows') or []) if r.get('ipAddress'))
for ip, q in sorted(c.items(), key=lambda kv: -kv[1]):
    print('   %-32s %d' % (ip, q))
print('   TOTAL de dispositivos: %d' % d.get('total'))"
