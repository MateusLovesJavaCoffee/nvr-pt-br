#!/usr/bin/env bash
# Cadastra um dispositivo SDK por CANAL dos gravadores, para reproduzir varios canais pela
# via do fabricante em vez de RTSP.
#
#   bash infra/cadastrar-sdk-canais.sh                    # tudo
#   HIK_CH="34 35" DH_CH="2 3" bash infra/cadastrar-sdk-canais.sh   # lote pequeno, para testar
#
# Por que SDK e nao RTSP: o RTSP do NVR Intelbras satura em ~6 sessoes simultaneas (medido).
# O SDK usa o protocolo proprietario, que normalmente permite bem mais canais ao mesmo tempo.
#
# NUMERACAO DE CANAL, o detalhe que engana:
#   Hikvision  -> canal IP comeca em 33 (33 = camera 1, 34 = camera 2, ...). Ver B-016.
#   Dahua/Intelbras -> canal comeca em 1.
#
# Idempotente: a chave e (ip, canal, tipo).
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GW="${GW:-http://127.0.0.1:8080}"

HIK_IP="${HIK_IP:-172.25.253.100}"
HIK_PORTA="${HIK_PORTA:-7730}"
HIK_SENHA="${HIK_SENHA:-rfw280205@}"
# 33..40 = cameras 1..8, 42 = camera 10 (as posicoes vazias do gravador ficam de fora)
HIK_CH="${HIK_CH:-33 34 35 36 37 38 39 40 42}"

DH_IP="${DH_IP:-172.25.0.28}"
DH_PORTA="${DH_PORTA:-37777}"
DH_SENHA="${DH_SENHA:-inter123}"
DH_CH="${DH_CH:-1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16}"

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }
AUTH=(-H "Authorization: Bearer $TOKEN")
JSON=(-H "Content-Type: application/json")
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT

curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=300" "${AUTH[@]}" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
for r in d.get('rows') or []:
    if r.get('ipAddress') and r.get('channel') is not None:
        print('%s|%s|%s' % (r['ipAddress'], r['channel'], r.get('type')))" > "$D/chaves"

cadastra() {
  local nome="$1" ip="$2" porta="$3" senha="$4" tipo="$5" canal="$6"
  if grep -qxF "${ip}|${canal}|${tipo}" "$D/chaves"; then
    printf -- '-- %-26s (canal %s ja cadastrado, pulando)\n' "$nome" "$canal"
    return
  fi
  printf -- '-- %-26s ' "$nome"
  "$PY" -c "
import json, sys
print(json.dumps({
    'deviceName': sys.argv[1],
    'ipAddress': sys.argv[2],
    'port': int(sys.argv[3]),
    'userName': 'admin',
    'password': sys.argv[4],
    'type': sys.argv[5],
    'channel': int(sys.argv[6]),
    'onlineType': '1',
    'status': 'ENABLE',
    'streamType': '1',
    'protocol': 'TCP',
    'streamMode': 'TCP-PASSIVE',
    'enableAudio': '0',
    'enableMp4': '0',
    'enableDisableNoneReader': '0',
    'onvifAuth': '1',
}))" "$nome" "$ip" "$porta" "$senha" "$tipo" "$canal" > "$D/dev.json"
  curl -s -m 40 -X POST "$GW/qs/device" "${AUTH[@]}" "${JSON[@]}" --data-binary @"$D/dev.json" \
    | "$PY" -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print('(resposta nao-JSON)'); sys.exit()
print('code=%s %s' % (d.get('code'), d.get('msg') or ''))"
}

echo "== Hikvision por SDK (canal IP a partir de 33)"
for c in $HIK_CH; do
  cam=$((c - 32))
  cadastra "$(printf 'SDK Hik Camera %02d' "$cam")" "$HIK_IP" "$HIK_PORTA" "$HIK_SENHA" 7 "$c"
done

echo
echo "== Intelbras/Dahua por SDK"
for c in $DH_CH; do
  cadastra "$(printf 'SDK Intelbras Canal %02d' "$c")" "$DH_IP" "$DH_PORTA" "$DH_SENHA" 9 "$c"
done

echo
echo "== total de dispositivos SDK"
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=300" "${AUTH[@]}" | "$PY" -c "
import sys, json
from collections import Counter
d = json.load(sys.stdin)
c = Counter((r.get('ipAddress'), r.get('type')) for r in (d.get('rows') or []) if r.get('type') in ('7', '9'))
for (ip, t), q in sorted(c.items()):
    print('   %-16s tipo=%s  %d canais' % (ip, t, q))
print('   total SDK: %d' % sum(c.values()))"
