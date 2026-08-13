#!/usr/bin/env bash
# Faz login no gateway resolvendo o captcha pelo Redis (o codigo fica em
# captcha_codes:<uuid>). Usado na validacao da Fase 5 para nao precisar desligar o
# captcha nem ler a imagem.
#
#   TOKEN=$(bash infra/login.sh admin admin123)
set -u
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
U="${1:-admin}"
P="${2:-admin123}"
GW="${GW:-http://127.0.0.1:8080}"

R=$(curl -s -m 20 "$GW/code")
UUID=$(printf '%s' "$R" | "$PY" -c "import sys,json;print(json.load(sys.stdin).get('uuid',''))" 2>/dev/null)
[ -z "$UUID" ] && { echo "ERRO: nao obtive uuid do captcha: $(printf '%s' "$R" | head -c 200)" >&2; exit 1; }

CODE=$(docker exec qsnvr-redis redis-cli -a 123456 --no-auth-warning GET "captcha_codes:$UUID" 2>/dev/null | tr -d '"' | tr -d '\r')
[ -z "$CODE" ] && { echo "ERRO: captcha nao encontrado no Redis para $UUID" >&2; exit 1; }

RESP=$(curl -s -m 25 -X POST "$GW/auth/login" -H "Content-Type: application/json" \
  -d "{\"username\":\"$U\",\"password\":\"$P\",\"code\":\"$CODE\",\"uuid\":\"$UUID\"}")

if [ "${VERBOSE:-0}" = "1" ]; then
  printf '%s\n' "$RESP" >&2
fi
printf '%s' "$RESP" | "$PY" -c "
import sys, json
d = json.load(sys.stdin)
t = (d.get('data') or {}).get('access_token')
if t:
    print(t)
else:
    print('LOGIN_FALHOU: ' + str(d.get('msg')), file=sys.stderr)
    sys.exit(1)
"
