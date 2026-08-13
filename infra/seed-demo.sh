#!/usr/bin/env bash
# Prepara um ambiente de demonstracao com aparencia de instalacao real.
#
#   bash infra/seed-demo.sh              # nomes + coordenadas + fotos
#   bash infra/seed-demo.sh coordenadas  # so nomes e coordenadas
#   bash infra/seed-demo.sh fotos        # so as fotos (snapshot)
#
# O que faz:
#   1. Da aos dispositivos nomes de pontos REAIS de Ponta Grossa-PR e posiciona cada um na
#      coordenada correspondente, para o mapa mostrar algo plausivel.
#   2. Preenche a foto de apresentacao (qs_device.snap) capturando um quadro pelo
#      /index/api/getSnap do ZLMediaKit -- o mesmo caminho que o cadastro passou a usar.
#
# NAO altera nada tecnico: IP, porta, canal, usuario, senha e live_address ficam intactos.
# So mexe em device_name, longitude, latitude e snap. Idempotente.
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

sql() { docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e "USE \`ry-cloud\`; $1" 2>/dev/null | grep -v Warning | tr -d '\r'; }
sqlw() { docker exec qsnvr-mysql mysql -uroot -phaoxin -e "USE \`ry-cloud\`; $1" 2>&1 | grep -v Warning; }

# id|nome|longitude|latitude   -- pontos reais de Ponta Grossa-PR
# A ordem segue os ids ja cadastrados (38..58); ajuste se os seus forem outros.
LOCAIS=(
  "38|NVR Central - Praca Barao|-50.16190|-25.09500"
  "39|Catedral Sant Ana - Frente|-50.16280|-25.09580"
  "40|NVR Terminal Central|-50.16010|-25.09370"
  "41|Estacao Saudade - Acesso|-50.16550|-25.09190"
  "42|Rodoviaria - Plataforma|-50.15310|-25.08940"
  "43|Terminal Central - Embarque|-50.16050|-25.09390"
  "44|Av. Vicente Machado, 200|-50.16420|-25.09610"
  "45|Av. Souza Naves - Trevo|-50.15020|-25.10230"
  "46|UEPG Campus Central|-50.15800|-25.08760"
  "47|Shopping Palladium - Entrada|-50.14470|-25.08360"
  "48|Estadio Germano Kruger|-50.16110|-25.06740"
  "49|Terminal Nova Russia|-50.17980|-25.06990"
  "50|Terminal Oficinas|-50.14440|-25.10750"
  "51|Parque Ambiental - Portaria|-50.13500|-25.11310"
  "52|Av. Carlos Cavalcanti|-50.15420|-25.08420"
  "53|Praca Marechal Floriano|-50.16350|-25.09760"
  "54|Terminal Uvaranas|-50.13720|-25.09920"
  "55|Av. Balduino Taques|-50.16480|-25.09330"
  "56|Rua Augusto Ribas|-50.16620|-25.09480"
  "57|Distrito Industrial - Portao 1|-50.19100|-25.11800"
  "58|Contorno Sul - km 3|-50.18300|-25.12600"
)

fase_coordenadas() {
  echo "== nomes e coordenadas"
  local n=0
  for L in "${LOCAIS[@]}"; do
    IFS='|' read -r id nome lng lat <<< "$L"
    existe="$(sql "SELECT COUNT(*) FROM qs_device WHERE id=$id;")"
    [ "${existe:-0}" = "1" ] || { printf '  id=%-3s (nao existe, pulando)\n' "$id"; continue; }
    # escapa a aspa simples para o SQL
    nome_sql="${nome//\'/\'\'}"
    sqlw "UPDATE qs_device SET device_name='$nome_sql', longitude=$lng, latitude=$lat WHERE id=$id;"
    n=$((n + 1))
    printf '  id=%-3s %-32s %s, %s\n' "$id" "$nome" "$lat" "$lng"
  done
  echo "  dispositivos posicionados: $n"
}

fase_fotos() {
  echo "== fotos (snapshot via getSnap do ZLMediaKit)"
  # Escreve dentro do container do modulo qs, que compartilha o volume com o nginx.
  local ok=0 falha=0
  while IFS=$'\t' read -r id code addr; do
    [ -n "${addr:-}" ] || { printf '  id=%-3s sem endereco RTSP\n' "$id"; continue; }
    printf '  id=%-3s ' "$id"
    tmp="/tmp/snap-$id.jpg"
    codigo="$(curl -s -m 40 -G "$Z/getSnap" \
        --data-urlencode "secret=$ZS" --data-urlencode "url=$addr" \
        --data-urlencode "timeout_sec=20" --data-urlencode "expire_sec=1" \
        -o "$tmp" -w '%{http_code}')"
    tamanho="$(wc -c < "$tmp" 2>/dev/null | tr -d ' ')"
    if [ "$codigo" != "200" ] || [ "${tamanho:-0}" -lt 1024 ]; then
      echo "FALHOU (http $codigo, ${tamanho:-0} bytes)"
      falha=$((falha + 1))
      rm -f "$tmp"
      continue
    fi
    nome="device-$code.jpg"
    docker exec qsnvr-qs mkdir -p /app/upload/snap
    docker cp "$tmp" "qsnvr-qs:/app/upload/snap/$nome" >/dev/null
    rm -f "$tmp"
    sqlw "UPDATE qs_device SET snap='http://${MEDIA_STREAM_IP:-172.25.0.67}/statics/snap/$nome' WHERE id=$id;"
    echo "OK ($tamanho bytes)"
    ok=$((ok + 1))
  done < <(sql "SELECT id, device_code, live_address FROM qs_device WHERE live_address IS NOT NULL AND live_address <> '' ORDER BY id;")
  echo "  fotos capturadas: $ok | falhas: $falha"
}


# Regioes: a tela de mapa carrega os dispositivos POR REGIAO (/qs/region/device/list), entao
# dispositivo sem regiao nao aparece no mapa mesmo tendo coordenada -- foi o que acontecia.
# Os codigos seguem o formato de 8 digitos que a tabela ja usa, derivados do IBGE:
# 41 = Parana, 199 = Ponta Grossa (4119905), e os dois ultimos digitos identificam o bairro.
REGIOES=(
  "41199000|Ponta Grossa|"
  "41199001|Centro|41199000"
  "41199002|Uvaranas|41199000"
  "41199003|Nova Russia|41199000"
  "41199004|Oficinas|41199000"
  "41199005|Contorno e Distrito Industrial|41199000"
)

# id do dispositivo -> codigo da regiao
VINCULOS=(
  "38|41199001" "39|41199001" "40|41199001" "41|41199001" "42|41199001"
  "43|41199001" "44|41199001" "53|41199001" "55|41199001" "56|41199001"
  "45|41199002" "46|41199002" "52|41199002" "54|41199002" "51|41199002"
  "47|41199003" "48|41199003" "49|41199003"
  "50|41199004"
  "57|41199005" "58|41199005"
)

fase_regioes() {
  echo "== regioes"
  for R in "${REGIOES[@]}"; do
    IFS='|' read -r codigo nome pai <<< "$R"
    ja="$(sql "SELECT COUNT(*) FROM qs_common_region WHERE device_id='$codigo';")"
    if [ "${ja:-0}" = "0" ]; then
      if [ -n "$pai" ]; then
        pid="$(sql "SELECT id FROM qs_common_region WHERE device_id='$pai' LIMIT 1;")"
        sqlw "INSERT INTO qs_common_region (device_id, name, parent_id, parent_device_id, create_time) VALUES ('$codigo', '$nome', ${pid:-NULL}, '$pai', NOW());"
      else
        sqlw "INSERT INTO qs_common_region (device_id, name, create_time) VALUES ('$codigo', '$nome', NOW());"
      fi
      printf '  + %-34s %s\n' "$nome" "$codigo"
    else
      sqlw "UPDATE qs_common_region SET name='$nome' WHERE device_id='$codigo';"
      printf '  = %-34s %s\n' "$nome" "$codigo"
    fi
  done

  echo "== vinculo dispositivo -> regiao"
  local n=0
  for V in "${VINCULOS[@]}"; do
    IFS='|' read -r id codigo <<< "$V"
    existe="$(sql "SELECT COUNT(*) FROM qs_device WHERE id=$id;")"
    [ "${existe:-0}" = "1" ] || continue
    sqlw "UPDATE qs_device SET gb_civil_code='$codigo' WHERE id=$id;"
    n=$((n + 1))
  done
  echo "  dispositivos vinculados: $n"
}

case "${1:-tudo}" in
  coordenadas) fase_coordenadas ;;
  regioes)     fase_regioes ;;
  fotos)       fase_fotos ;;
  tudo)        fase_regioes; echo; fase_coordenadas; echo; fase_fotos ;;
  *) echo "uso: $0 {regioes|coordenadas|fotos|tudo}" >&2; exit 2 ;;
esac

echo
echo "== conferencia"
sql "SELECT CONCAT('  com coordenada: ', SUM(longitude IS NOT NULL AND latitude IS NOT NULL), '/', COUNT(*)) FROM qs_device WHERE id>=38;"
sql "SELECT CONCAT('  com foto:       ', SUM(snap IS NOT NULL AND snap <> ''), '/', COUNT(*)) FROM qs_device WHERE id>=38;"
sql "SELECT CONCAT('  com regiao:     ', SUM(gb_civil_code IS NOT NULL AND gb_civil_code <> ''), '/', COUNT(*)) FROM qs_device WHERE id>=38;"
