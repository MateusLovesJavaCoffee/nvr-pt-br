#!/usr/bin/env bash
# Cadastra os dispositivos reais do ambiente do cliente.
#
#   bash infra/cadastrar-dispositivos.sh
#
# type (sys_dict_data qs_live_stream_type):
#   7 = Hikvision SDK   9 = Dahua SDK   5 = ONVIF   1 = RTSP
# onlineType (qs_online_type): 1 = cadastro manual
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GW="${GW:-http://127.0.0.1:8080}"

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)"
[ -z "$TOKEN" ] && { echo "ERRO: login falhou" >&2; exit 1; }

criar() {
  local nome="$1" ip="$2" porta="$3" user="$4" senha="$5" tipo="$6" canal="$7"
  echo "-- $nome ($ip:$porta tipo=$tipo)"
  curl -s -m 40 -X POST "$GW/qs/device" \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d "{\"deviceName\":\"$nome\",\"ipAddress\":\"$ip\",\"port\":$porta,
         \"userName\":\"$user\",\"password\":\"$senha\",\"type\":\"$tipo\",
         \"channel\":$canal,\"onlineType\":\"1\",\"status\":\"ENABLE\",
         \"streamType\":\"1\",\"protocol\":\"TCP\",\"enableAudio\":\"0\",
         \"enableMp4\":\"0\",\"enableDisableNoneReader\":\"0\",\"onvifAuth\":\"1\",
         \"streamMode\":\"TCP-PASSIVE\"}" | head -c 300
  echo
}

# Hikvision — porta de SERVICO do SDK (nao a http)
criar "NVR Hikvision"     172.25.253.100 7730 admin 'rfw280205@' 7 1
criar "Camera Hikvision"  172.25.253.108 8000 admin 'rfw280205@' 7 1
# Intelbras/Dahua — porta de servico 37777
criar "Intelbras Dahua"   172.25.0.28    37777 admin 'inter123'  9 1

echo
echo "== dispositivos cadastrados =="
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=20" -H "Authorization: Bearer $TOKEN" \
 | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
print('total:', d.get('total'))
for r in d.get('rows') or []:
    print(f\"  id={r.get('id')}  {r.get('deviceName'):<20} {r.get('ipAddress')}:{r.get('port')}  tipo={r.get('type')}  status={r.get('deviceStatus')}\")
"
