#!/usr/bin/env bash
# Cadastra os dispositivos de video por RTSP (tipo 1): as duas Hikvision e os 16 canais
# do NVR Intelbras.
#
#   bash infra/cadastrar-rtsp.sh
#
# Por que RTSP e nao SDK para os canais do gravador: o caminho RTSP esta comprovado ponta
# a ponta com video real (infra/testar-ao-vivo.sh), enquanto o SDK abre uma sessao nativa
# por canal. Os dois convivem -- os mesmos gravadores tambem estao cadastrados como SDK
# (infra/cadastrar-dispositivos.sh), o que da PTZ e reproducao da gravacao do proprio
# gravador.
#
# As portas RTSP NAO sao a padrao 554 nos gravadores (ver B-018):
#   NVR Hikvision     7732
#   Camera Hikvision   554
#   NVR Intelbras    37755
#
# Idempotente por nome do dispositivo.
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
AUTH=(-H "Authorization: Bearer $TOKEN")
JSON=(-H "Content-Type: application/json")
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT

urlenc() { "$PY" -c "import urllib.parse,sys; print(urllib.parse.quote(sys.argv[1], safe=''))" "$1"; }

# Identidade do canal e (ip, canal), NAO o nome: o nome pode ser trocado depois -- o
# infra/seed-demo.sh renomeia os dispositivos para nomes de locais reais. Comparar por nome
# fez o script recadastrar os 16 canais do Intelbras como duplicata. Ver B-039.
echo "== canais ja cadastrados (chave: ip + canal)"
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=300" "${AUTH[@]}" \
  | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
for r in d.get('rows') or []:
    if r.get('ipAddress') and r.get('channel') is not None:
        print('%s|%s' % (r['ipAddress'], r['channel']))" > "$D/chaves"
wc -l < "$D/chaves" | sed 's/^/   /'

# nome|ip|porta_rtsp|usuario|senha|canal|caminho
cadastra() {
  local nome="$1" ip="$2" porta="$3" usuario="$4" senha="$5" canal="$6" caminho="$7"
  if grep -qxF "${ip}|${canal}" "$D/chaves"; then
    printf -- '-- %-24s (canal %s de %s ja cadastrado, pulando)\n' "$nome" "$canal" "$ip"
    return
  fi
  local url="rtsp://$(urlenc "$usuario"):$(urlenc "$senha")@${ip}:${porta}${caminho}"
  printf -- '-- %-24s ' "$nome"
  "$PY" -c "
import json, sys
print(json.dumps({
    'deviceName': sys.argv[1],
    'ipAddress': sys.argv[2],
    'port': int(sys.argv[3]),
    'rtspPort': int(sys.argv[3]),
    'userName': sys.argv[4],
    'password': sys.argv[5],
    'liveAddress': sys.argv[6],
    'channel': int(sys.argv[7]),
    'type': '1',
    'streamType': '1',
    # TCP: o RTP em UDP nao volta para dentro do container (ver B-023 e B-027)
    'protocol': 'TCP',
    'streamMode': 'TCP-PASSIVE',
    'onlineType': '1',
    'status': 'ENABLE',
    'enableAudio': '0',
    'enableMp4': '0',
    'enableDisableNoneReader': '0',
    'onvifAuth': '1',
}))" "$nome" "$ip" "$porta" "$usuario" "$senha" "$url" "$canal" > "$D/dev.json"
  curl -s -m 30 -X POST "$GW/qs/device" "${AUTH[@]}" "${JSON[@]}" --data-binary @"$D/dev.json" \
    | "$PY" -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print('(resposta nao-JSON)'); sys.exit()
print('code=%s %s' % (d.get('code'), d.get('msg') or ''))"
}

HIK_SENHA="${HIK_SENHA:-rfw280205@}"
DH_SENHA="${DH_SENHA:-inter123}"

echo
echo "== Hikvision"
# Canal 101 = canal 1, stream principal, na numeracao /Streaming/Channels/<canal><stream>
cadastra "Camera Hikvision RTSP" 172.25.253.108 554  admin "$HIK_SENHA" 1 "/Streaming/Channels/101"
cadastra "NVR Hikvision D1"      172.25.253.100 7732 admin "$HIK_SENHA" 1 "/Streaming/Channels/101"

echo
echo "== NVR Hikvision, canais com camera"
# Canais descobertos por sondagem com o getSnap do ZLMediaKit. O NVR tem 16 posicoes, mas
# so estas tem camera ligada -- as vazias respondem HTTP 200 com o logo.png do ZLM
# (exatos 47255 bytes), nao com um quadro. Conferir tamanho, nao codigo HTTP. Ver B-038.
#
# Caminho: /Streaming/Channels/<canal><stream>, stream 01 = principal, 02 = secundario.
HIK_CANAIS="${HIK_CANAIS:-1 2 3 4 5 6 7 8 10}"
for n in $HIK_CANAIS; do
  cadastra "$(printf 'Hikvision Canal %02d' "$n")" 172.25.253.100 7732 admin "$HIK_SENHA" \
           "$n" "/Streaming/Channels/${n}01"
done

echo
echo "== NVR Intelbras/Dahua, 16 canais"
for n in $(seq 1 16); do
  cadastra "$(printf 'Intelbras Canal %02d' "$n")" 172.25.0.28 37755 admin "$DH_SENHA" \
           "$n" "/cam/realmonitor?channel=${n}&subtype=0"
done

echo
echo "== total apos o cadastro"
curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=300" "${AUTH[@]}" \
  | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
print('   total:', d.get('total'))
for r in sorted(d.get('rows') or [], key=lambda r: r.get('id') or 0):
    print('   id=%-4s %-24s %-16s tipo=%-3s canal=%-4s %s' % (
        r.get('id'), (r.get('deviceName') or '')[:24], r.get('ipAddress'),
        r.get('type'), r.get('channel'), r.get('deviceStatus')))"
