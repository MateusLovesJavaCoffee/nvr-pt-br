#!/usr/bin/env bash
# Padroniza o cadastro: TUDO por SDK do fabricante, um grupo por gravador.
#
#   bash infra/padronizar-sdk.sh testar    # so testa login SDK em cada gravador
#   bash infra/padronizar-sdk.sh limpar    # remove os cadastros RTSP (tipo 1)
#   bash infra/padronizar-sdk.sh cadastrar # cadastra canal por canal via SDK
#   bash infra/padronizar-sdk.sh grupos    # cria 1 grupo por gravador e vincula
#   bash infra/padronizar-sdk.sh tudo
#
# POR QUE SDK E NAO RTSP: medido neste ambiente, o NVR Intelbras local entrega ~6 streams
# RTSP simultaneos e ~8 por SDK. O SDK tambem da PTZ e reproducao da gravacao do proprio
# gravador, que o RTSP nao da.
#
# NUMERACAO DE CANAL, o detalhe que engana:
#   Hikvision -> canal IP comeca em 33 (33 = camera 1). Ver B-016.
#   Dahua/Intelbras -> canal comeca em 1.
#
# Gravador que nao aceitar login SDK e IGNORADO, conforme pedido.
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GW="${GW:-http://127.0.0.1:8080}"
D="$(mktemp -d)"
trap 'rm -rf "$D"' EXIT

TOKEN="$(bash "$WS/infra/login.sh" admin admin123)" || { echo "ERRO: login falhou" >&2; exit 1; }
AUTH=(-H "Authorization: Bearer $TOKEN")
JSON=(-H "Content-Type: application/json")

sql()  { docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; $1" 2>/dev/null | grep -v Warning | tr -d '\r'; }
sqlw() { docker exec qsnvr-mysql mysql -uroot -phaoxin -e "USE \`ry-cloud\`; $1" 2>&1 | grep -v Warning; }

# ---------------------------------------------------------------- inventario de gravadores
# rotulo|host|porta_sdk|usuario|senha|tipo|canais
# tipo 7 = SDK Hikvision, 9 = SDK Dahua/Intelbras
inventario() {
  cat <<'EOF'
NVR Hikvision|172.25.253.100|7730|admin|rfw280205@|7|33 34 35 36 37 38 39 40 42
Camera Hikvision|172.25.253.108|8000|admin|rfw280205@|7|1
NVR Intelbras Local|172.25.0.28|37777|admin|inter123|9|1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16
EOF
  # os DVRs da planilha entram como Dahua; os canais vem da sondagem quando existir
  "$PY" - "$WS" <<'PY'
import json, os, sys
ws = sys.argv[1]
devs = json.load(open(ws + '/infra/dispositivos-dguard.json'))
try:
    canais = json.load(open(ws + '/infra/canais-dguard.json'))
except Exception:
    canais = {}
for d in devs:
    if not d['sdk']:
        continue
    ch = canais.get(d['conta']) or list(range(1, 17))
    print('|'.join(['DVR ' + d['conta'].upper(), d['host'], d['sdk'],
                    d['usuario'], d['senha'], '9',
                    ' '.join(str(c) for c in ch)]))
PY
}

# ------------------------------------------------------------------------- cadastro unitario
cadastra() {
  local nome="$1" host="$2" porta="$3" user="$4" senha="$5" tipo="$6" canal="$7"
  "$PY" - "$nome" "$host" "$porta" "$user" "$senha" "$tipo" "$canal" > "$D/dev.json" <<'PY'
import json, sys
nome, host, porta, user, senha, tipo, canal = sys.argv[1:8]
print(json.dumps({
    'deviceName': nome, 'ipAddress': host, 'port': int(porta),
    'userName': user, 'password': senha, 'type': tipo, 'channel': int(canal),
    'onlineType': '1', 'status': 'ENABLE', 'streamType': '1',
    'protocol': 'TCP', 'streamMode': 'TCP-PASSIVE',
    'enableAudio': '0', 'enableMp4': '0',
    'enableDisableNoneReader': '0', 'onvifAuth': '1',
}))
PY
  curl -s -m 90 -X POST "$GW/qs/device" "${AUTH[@]}" "${JSON[@]}" --data-binary @"$D/dev.json" \
    | "$PY" -c "
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    print('sem-resposta'); raise SystemExit
print('%s|%s' % (d.get('code'), (d.get('msg') or '')[:60]))"
}

fase_testar() {
  echo "== teste de login SDK, 1 canal por gravador"
  inventario > "$D/inv"
  : > "$WS/infra/gravadores-ok.txt"
  while IFS='|' read -r nome host porta user senha tipo canais; do
    [ -n "${host:-}" ] || continue
    primeiro="$(echo "$canais" | awk '{print $1}')"
    printf '  %-22s %-30s ' "$nome" "$host"
    r="$(cadastra "TESTE $nome" "$host" "$porta" "$user" "$senha" "$tipo" "$primeiro")"
    cod="${r%%|*}"
    if [ "$cod" = "200" ]; then
      echo "LOGIN OK"
      echo "$nome" >> "$WS/infra/gravadores-ok.txt"
      # remove o registro de teste
      id="$(sql "SELECT id FROM qs_device WHERE device_name='TESTE $nome' LIMIT 1;")"
      [ -n "$id" ] && curl -s -m 30 -X DELETE "$GW/qs/device/$id" "${AUTH[@]}" >/dev/null
    else
      echo "FALHOU (${r#*|})"
    fi
  done < "$D/inv"
  echo "  gravadores aptos: $(wc -l < "$WS/infra/gravadores-ok.txt" | tr -d ' ')"
}

fase_limpar() {
  echo "== removendo cadastros RTSP (tipo 1)"
  ids="$(sql "SELECT GROUP_CONCAT(id) FROM qs_device WHERE type='1';")"
  if [ -z "$ids" ] || [ "$ids" = "NULL" ]; then
    echo "  nenhum RTSP cadastrado"
  else
    n="$(echo "$ids" | tr ',' '\n' | wc -l | tr -d ' ')"
    sqlw "DELETE FROM qs_device WHERE type='1';"
    echo "  removidos: $n"
  fi
}

fase_cadastrar() {
  echo "== cadastro por SDK, canal por canal"
  inventario > "$D/inv"
  # chave de idempotencia: host + canal + tipo (nome pode mudar depois; ver B-039)
  curl -s -m 25 "$GW/qs/device/list?pageNum=1&pageSize=500" "${AUTH[@]}" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
for r in d.get('rows') or []:
    if r.get('ipAddress') and r.get('channel') is not None:
        print('%s|%s|%s' % (r['ipAddress'], r['channel'], r.get('type')))" > "$D/chaves"

  while IFS='|' read -r nome host porta user senha tipo canais; do
    [ -n "${host:-}" ] || continue
    # se ja sabemos que o gravador nao aceita SDK, ignora (conforme pedido)
    if [ -f "$WS/infra/gravadores-ok.txt" ] && ! grep -qxF "$nome" "$WS/infra/gravadores-ok.txt"; then
      printf -- '-- %-22s IGNORADO (login SDK nao funcionou)\n' "$nome"
      continue
    fi
    ok=0; falha=0; pulou=0
    for c in $canais; do
      if grep -qxF "${host}|${c}|${tipo}" "$D/chaves"; then pulou=$((pulou + 1)); continue; fi
      # Hikvision: canal 33 e a camera 1, entao o rotulo mostra a camera, nao o canal bruto
      if [ "$tipo" = "7" ] && [ "$c" -ge 33 ]; then rot=$((c - 32)); else rot="$c"; fi
      r="$(cadastra "$(printf '%s CH%02d' "$nome" "$rot")" "$host" "$porta" "$user" "$senha" "$tipo" "$c")"
      if [ "${r%%|*}" = "200" ]; then ok=$((ok + 1)); else falha=$((falha + 1)); fi
    done
    printf -- '-- %-22s ok=%-3s falha=%-3s ja_existia=%s\n' "$nome" "$ok" "$falha" "$pulou"
  done < "$D/inv"
}

fase_grupos() {
  echo "== um grupo por gravador"
  inventario > "$D/inv"
  i=10
  while IFS='|' read -r nome host porta user senha tipo canais; do
    [ -n "${host:-}" ] || continue
    qtd="$(sql "SELECT COUNT(*) FROM qs_device WHERE ip_address='$host';")"
    [ "${qtd:-0}" = "0" ] && { printf -- '-- %-22s sem dispositivos, grupo nao criado\n' "$nome"; i=$((i + 1)); continue; }
    # codigo de 20 digitos no formato que a tabela usa; 002157 = grupo de negocio (GB28181)
    codigo="$(printf '110101010021570000%02d' "$i")"
    ja="$(sql "SELECT COUNT(*) FROM qs_common_group WHERE device_id='$codigo';")"
    if [ "${ja:-0}" = "0" ]; then
      sqlw "INSERT INTO qs_common_group (device_id, name, business_group, civil_code, create_time) VALUES ('$codigo', '$nome', '$codigo', '41199000', NOW());"
    else
      sqlw "UPDATE qs_common_group SET name='$nome' WHERE device_id='$codigo';"
    fi
    sqlw "UPDATE qs_device SET gb_business_group_id='$codigo' WHERE ip_address='$host';"
    printf -- '-- %-22s %s  %s dispositivos\n' "$nome" "$codigo" "$qtd"
    i=$((i + 1))
  done < "$D/inv"
}

case "${1:-tudo}" in
  testar)    fase_testar ;;
  limpar)    fase_limpar ;;
  cadastrar) fase_cadastrar ;;
  grupos)    fase_grupos ;;
  tudo)      fase_testar; echo; fase_limpar; echo; fase_cadastrar; echo; fase_grupos ;;
  *) echo "uso: $0 {testar|limpar|cadastrar|grupos|tudo}" >&2; exit 2 ;;
esac

echo
echo "== situacao final"
sql "SELECT CONCAT('  tipo ', type, ': ', COUNT(*), ' dispositivos') FROM qs_device GROUP BY type;"
docker exec qsnvr-mysql mysql -uroot -phaoxin --default-character-set=utf8 -t -e "USE \`ry-cloud\`;
 SELECT g.name AS grupo, COUNT(d.id) AS dispositivos
   FROM qs_common_group g LEFT JOIN qs_device d ON d.gb_business_group_id = g.device_id
  GROUP BY g.name ORDER BY dispositivos DESC;" 2>&1 | grep -v Warning
