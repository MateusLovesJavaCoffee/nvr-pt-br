#!/usr/bin/env bash
# Sobe o subconjunto de modulos necessario para validar as telas principais (D-016).
# Ordem: gateway -> auth -> system -> qs -> zlm.
#
#   bash infra/subir-modulos.sh
#
# Logs em infra/logs/<modulo>.log. Para parar: bash infra/parar-modulos.sh

set -u
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BE="$WS/ruoyi-qs-nvr"
LOGS="$WS/infra/logs"
export JAVA_HOME="/c/Program Files/Microsoft/jdk-17.0.20.8-hotspot"
JAVA="$JAVA_HOME/bin/java"

mkdir -p "$LOGS"

start() {
  local nome="$1" jar="$2"
  if [ ! -f "$jar" ]; then
    echo "  [FALTA] $nome -> $jar"
    return 1
  fi
  echo "  iniciando $nome"
  ( cd "$BE" && "$JAVA" -Dfile.encoding=UTF-8 -Xms256m -Xmx512m -jar "$jar" \
      > "$LOGS/$nome.log" 2>&1 & echo $! > "$LOGS/$nome.pid" )
}

start gateway "$BE/ruoyi-gateway/target/ruoyi-gateway.jar"
start auth    "$BE/ruoyi-auth/target/ruoyi-auth.jar"
start system  "$BE/ruoyi-modules/ruoyi-system/target/ruoyi-modules-system.jar"
start qs      "$BE/ruoyi-modules/ruoyi-qs/target/ruoyi-modules-qs.jar"
start zlm     "$BE/ruoyi-modules/ruoyi-zlm/target/ruoyi-modules-zlm.jar"

echo
echo "PIDs:"
for f in "$LOGS"/*.pid; do echo "  $(basename "$f" .pid) = $(cat "$f")"; done
