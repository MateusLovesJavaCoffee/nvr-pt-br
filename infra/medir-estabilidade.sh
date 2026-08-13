#!/usr/bin/env bash
# Mede estabilidade de streams: sobe N canais, observa por um periodo e conta quantas
# vezes o ZLM perdeu a sessao com a fonte (teardown) e teve que reconectar.
#
#   bash infra/medir-estabilidade.sh <segundos> <id...>
#
# Serve para separar "o codigo esta errado" de "o gravador nao aguenta N sessoes":
# se o numero de teardowns cresce com a quantidade de canais, o limite e do dispositivo.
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
DUR="${1:?uso: medir-estabilidade.sh <segundos> <id...>}"
shift
IDS=("$@")

sql() { docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; $1" 2>/dev/null | grep -v Warning | tr -d '\r'; }

echo "== limpando todos os proxies rtsp"
for id in $(sql "SELECT id FROM qs_device WHERE type='1';"); do
  C="$(sql "SELECT device_code FROM qs_device WHERE id=$id;")"
  curl -s -m 8 -G "$Z/delStreamProxy" --data-urlencode "secret=$ZS" \
       --data-urlencode "key=__defaultVhost__/rtsp/$C" >/dev/null
done
sleep 4

echo "== subindo ${#IDS[@]} canais"
for id in "${IDS[@]}"; do
  sql "SELECT device_code, live_address FROM qs_device WHERE id=$id;" > /tmp/estab-row
  C="$(cut -f1 /tmp/estab-row)"; A="$(cut -f2 /tmp/estab-row)"
  r=$(curl -s -m 30 -G "$Z/addStreamProxy" --data-urlencode "secret=$ZS" \
      --data-urlencode "vhost=__defaultVhost__" --data-urlencode "app=rtsp" \
      --data-urlencode "stream=$C" --data-urlencode "url=$A" \
      --data-urlencode "rtp_type=0" --data-urlencode "timeout_sec=15" \
      | tr -d '\n\t ' )
  case "$r" in *'"code":0'*) printf '.' ;; *) printf '\n   id=%s FALHOU: %s\n' "$id" "$r" ;; esac
done
echo

echo "== observando por ${DUR}s"
INI_TD=$(docker logs qsnvr-zlm 2>&1 | grep -ac 'teardown' || echo 0)
INI_RT=$(docker logs qsnvr-zlm 2>&1 | grep -ac 'PlayerProxy.cpp:267' || echo 0)
sleep 5
for i in $(seq 1 $((DUR / 20))); do
  n=$(curl -s -m 10 "$Z/getMediaList?secret=$ZS" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
print(len({(m.get('app'), m.get('stream')) for m in d.get('data') or []}))" 2>/dev/null || echo '?')
  printf '   t=%3ds  %s streams ativos\n' "$((i * 20))" "$n"
  sleep 20
done
FIM_TD=$(docker logs qsnvr-zlm 2>&1 | grep -ac 'teardown' || echo 0)
FIM_RT=$(docker logs qsnvr-zlm 2>&1 | grep -ac 'PlayerProxy.cpp:267' || echo 0)

echo
echo "== resultado para ${#IDS[@]} canais em ${DUR}s"
echo "   teardowns:    $((FIM_TD - INI_TD))"
echo "   reconexoes:   $((FIM_RT - INI_RT))"
echo "   por canal:    $("$PY" -c "print('%.2f' % (($FIM_TD - $INI_TD) / max(1, ${#IDS[@]})))")"
