#!/usr/bin/env bash
# Roteiro de validacao das funcionalidades prioritarias, contra os dispositivos reais.
#
#   bash infra/validar-funcionalidades.sh
#
# Cobre: ao vivo (RTSP e SDK), gravacao em nuvem, reproducao (nuvem e dispositivo),
# plano de gravacao e alarmes. Cada teste imprime o codigo e a mensagem da API, para
# que a evidencia fique legivel.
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

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }
AUTH=(-H "Authorization: Bearer $TOKEN")
JSON=(-H "Content-Type: application/json")

# ids cadastrados: 38 NVR SDK, 39 camera SDK, 40 dahua SDK, 41/42/43 os mesmos via RTSP
ID_CAM_SDK=39; ID_NVR_SDK=38; ID_DH_SDK=40
ID_CAM_RTSP=41; ID_NVR_RTSP=42; ID_DH_RTSP=43

mostra() { "$PY" -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print('    (resposta nao-JSON)'); sys.exit()
code = d.get('code')
msg = d.get('msg')
data = d.get('data')
extra = ''
if isinstance(data, dict):
    for k in ('ws_flv','flv','hls','rtsp','rtmp','fmp4','url','rtspUrl'):
        if data.get(k):
            extra = k + '=' + str(data[k])[:78]; break
    if not extra:
        extra = json.dumps(data, ensure_ascii=False)[:110]
elif data is not None:
    extra = json.dumps(data, ensure_ascii=False)[:110]
print(f'    code={code} msg={msg!r}')
if extra: print('    ' + extra)
"; }

titulo() { printf '\n== %s\n' "$1"; }

titulo "1. AO VIVO — tipo RTSP (streamPullPlay, ZLM puxa o RTSP)"
for id in $ID_CAM_RTSP $ID_NVR_RTSP $ID_DH_RTSP; do
  printf '  dispositivo %s\n' "$id"
  curl -s -m 30 -X POST "$GW/zlm/streamPullPlay" "${AUTH[@]}" "${JSON[@]}" \
    -d "{\"id\":$id,\"app\":\"rtsp\",\"streamId\":\"dev$id\",\"enableAudio\":\"1\",\"enableMp4\":\"0\"}" | mostra
done

titulo "2. AO VIVO — tipo SDK (rtpPlay: SDK entrega o quadro, modulo empurra RTP no ZLM)"
for par in "$ID_CAM_SDK:haikang" "$ID_NVR_SDK:haikang" "$ID_DH_SDK:dahua"; do
  id=${par%:*}; app=${par#*:}
  code=$(docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; SELECT device_code FROM qs_device WHERE id=$id;" 2>/dev/null | grep -v Warning | tr -d '\r')
  printf '  dispositivo %s (app=%s stream=%s)\n' "$id" "$app" "$code"
  curl -s -m 40 -X POST "$GW/zlm/rtpPlay" "${AUTH[@]}" "${JSON[@]}" \
    -d "{\"id\":$id,\"app\":\"$app\",\"streamId\":\"$code\",\"tcpMode\":\"0\",\"type\":\"$( [ "$app" = dahua ] && echo 9 || echo 7 )\"}" | mostra
done

titulo "3. STREAMS ATIVOS NO ZLM (prova de video real)"
curl -s -m 15 "$Z/getMediaList?secret=$ZS" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
vistos = set()
for m in d.get('data') or []:
    k = (m.get('app'), m.get('stream'))
    if k in vistos: continue
    vistos.add(k)
    tr = m.get('tracks') or []
    v = next((t for t in tr if t.get('codec_type') == 0), {})
    print(f\"    {m.get('app')}/{m.get('stream')[:28]:<28} {v.get('width','?')}x{v.get('height','?')} \"
          f\"fps={v.get('fps','?')} {v.get('codec_id_name','?')} leitores={m.get('readerCount')}\")
if not vistos: print('    (nenhum stream ativo)')
"

titulo "4. PLANO DE GRAVACAO"
curl -s -m 25 "$GW/zlm/recordPlan/list?pageNum=1&pageSize=5" "${AUTH[@]}" | mostra

titulo "5. GRAVACAO EM NUVEM — lista"
curl -s -m 25 "$GW/zlm/cloudRecord/list?pageNum=1&pageSize=5" "${AUTH[@]}" | mostra

titulo "6. ALARMES — lista"
curl -s -m 25 "$GW/qs/alarm/list?pageNum=1&pageSize=5" "${AUTH[@]}" | mostra

titulo "7. SNAPSHOTS — lista"
curl -s -m 25 "$GW/qs/snapshot/list?pageNum=1&pageSize=5" "${AUTH[@]}" | mostra

titulo "8. REPRODUCAO NO DISPOSITIVO — gravacoes do dia (SDK)"
HOJE=$(date +%Y-%m-%d)
printf '  NVR Hikvision canal 33, %s\n' "$HOJE"
curl -s -m 40 "$GW/haikang/device/getRecMonth/$ID_NVR_SDK/33" "${AUTH[@]}" | mostra
printf '  Intelbras/Dahua canal 1, %s\n' "$HOJE"
curl -s -m 40 "$GW/dahua/device/queryRecord/$ID_DH_SDK/1" "${AUTH[@]}" | mostra

titulo "9. CJK remanescente nas respostas"
for u in "/qs/device/list?pageNum=1&pageSize=5" "/qs/alarm/list?pageNum=1&pageSize=5" \
         "/zlm/mediaServer/list" "/zlm/cloudRecord/list?pageNum=1&pageSize=5"; do
  n=$(curl -s -m 25 "$GW$u" "${AUTH[@]}" | grep -cP '[\x{4e00}-\x{9fff}]' 2>/dev/null || echo 0)
  printf '    %-46s CJK=%s\n' "$u" "$n"
done
echo
echo "== fim =="
