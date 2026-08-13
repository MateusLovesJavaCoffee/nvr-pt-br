#!/usr/bin/env bash
# Migra a stack para outra maquina da rede, por SSH com chave.
#
#   bash infra/migrar-para-remoto.sh enviar     # transfere o fonte
#   bash infra/migrar-para-remoto.sh buildar    # compila backend e frontend no remoto
#   bash infra/migrar-para-remoto.sh subir      # gera o seed e sobe os containers
#   bash infra/migrar-para-remoto.sh validar    # confere o que subiu
#   bash infra/migrar-para-remoto.sh tudo
#
# Por etapas de proposito: o envio leva minutos e o build tambem, e quando algo falha
# vale retomar de onde parou em vez de repetir tudo.
#
# Variaveis: REMOTO (user@host), DIR (destino), IP_REMOTO (vai para MEDIA_STREAM_IP).
set -uo pipefail
if [ -z "${PY:-}" ]; then
  for _c in python python3; do
    if "$_c" -c "" >/dev/null 2>&1; then PY="$_c"; break; fi
  done
fi
[ -n "${PY:-}" ] || { echo "ERRO: nenhum interpretador python funcional no PATH" >&2; exit 1; }
WS="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTO="${REMOTO:-iris@172.25.0.67}"
DIR="${DIR:-nvr-stream}"
IP_REMOTO="${IP_REMOTO:-172.25.0.67}"

# Caminhos das ferramentas instaladas sem privilegio no remoto (infra/RELATORIO-REMOTO.md).
# O Java 21 e o Node 18 do sistema continuam sendo o default de lá, entao o build precisa
# exportar estes valores explicitamente.
AMB='export JAVA_HOME=$HOME/opt/jdk17; export PATH="$JAVA_HOME/bin:$HOME/opt/node20/bin:$HOME/opt/maven/bin:$PATH"'

SSH=(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=15 "$REMOTO")

remoto() { "${SSH[@]}" "$@"; }

etapa() { printf '\n\033[1m== %s\033[0m\n' "$1"; }

fase_enviar() {
  etapa "verificando acesso"
  remoto 'echo "  conectado em $(hostname), $(nproc) nucleos, $(free -m | awk "/^Mem/{print \$7}") MB livres"' \
    || { echo "ERRO: SSH por chave falhou para $REMOTO" >&2; exit 1; }

  etapa "enviando o fonte (sem target/, node_modules/, dist/)"
  # infra/.env fica FORA: ele carrega o MEDIA_STREAM_IP, que e diferente em cada
  # maquina. Levar o .env local sobrescreve o do remoto e faz o sistema entregar ao
  # navegador URLs de video apontando para a maquina errada -- sintoma tracoeiro,
  # porque a outra maquina esta na mesma LAN e a URL parece funcionar.
  # rsync nao existe no Git Bash do Windows, entao tar por SSH. -z porque a rede e o
  # gargalo aqui, nao a CPU. O .git vai junto: os commits sao a documentacao das correcoes.
  remoto "mkdir -p ~/$DIR"
  tar -C "$WS" -czf - \
      --exclude='*/target' --exclude='node_modules' --exclude='*/dist' \
      --exclude='*.log' --exclude='logs'       --exclude='infra/.env' \
      ruoyi-qs-nvr ruoyi-qs-nvr-ui infra i18n *.md \
    | remoto "tar -C ~/$DIR -xzf -"
  remoto "du -sh ~/$DIR | sed 's/^/  /'"

  etapa "ajustando o endereco de midia para o host remoto"
  # MEDIA_STREAM_IP entra DENTRO das URLs de video que o navegador abre (D-047).
  remoto "printf 'MEDIA_STREAM_IP=%s\nUI_PORT=80\n' '$IP_REMOTO' > ~/$DIR/infra/.env; cat ~/$DIR/infra/.env | sed 's/^/  /'"
}

fase_buildar() {
  etapa "compilando o backend (28 nucleos disponiveis)"
  remoto "$AMB; cd ~/$DIR/ruoyi-qs-nvr && mvn -q -T1C -DskipTests clean package 2>&1 | tail -25"
  remoto "ls -la ~/$DIR/ruoyi-qs-nvr/ruoyi-modules/*/target/*.jar ~/$DIR/ruoyi-qs-nvr/ruoyi-gateway/target/*.jar ~/$DIR/ruoyi-qs-nvr/ruoyi-auth/target/*.jar 2>/dev/null | awk '{print \"  \" \$5, \$9}' | sed 's#/home/[^ ]*/target/#  #'"

  etapa "compilando o frontend"
  remoto "$AMB; cd ~/$DIR/ruoyi-qs-nvr-ui && (npm ci --no-audit --no-fund 2>&1 | tail -4) && (npm run build:prod 2>&1 | tail -6) && du -sh dist | sed 's/^/  /'"
}

fase_subir() {
  etapa "gerando o seed do banco com o IP do host remoto"
  remoto "cd ~/$DIR && MEDIA_STREAM_IP=$IP_REMOTO python3 infra/gerar-init.py 2>&1 | tail -5"

  etapa "preparando a lib nativa do JNA (exec-stack)"
  # A libjnidispatch.so da JNA 3.0.9 vem com PT_GNU_STACK executavel e o kernel recusa
  # carregar; o script zera o bit PF_X (equivalente a `execstack -c`). Ver D-038.
  remoto "cd ~/$DIR && python3 infra/preparar-jna.py 2>&1 | tail -5"

  etapa "subindo os containers"
  remoto "cd ~/$DIR && docker compose -f infra/docker-compose.yml up -d 2>&1 | tail -20"

  etapa "aguardando os modulos registrarem no Nacos"
  remoto "for i in \$(seq 1 40); do
            n=\$(curl -s -m 5 'http://127.0.0.1:8848/nacos/v1/ns/service/list?pageNo=1&pageSize=50' 2>/dev/null | grep -o 'ruoyi-[a-z0-9-]*' | sort -u | wc -l)
            echo \"  \$n servicos registrados\"
            [ \"\$n\" -ge 8 ] && break
            sleep 15
          done"
}

fase_validar() {
  etapa "containers"
  remoto "docker ps --format '  {{.Names}}\t{{.Status}}' | sort"

  etapa "servicos no Nacos"
  remoto "curl -s -m 10 'http://127.0.0.1:8848/nacos/v1/ns/service/list?pageNo=1&pageSize=50' | grep -o 'ruoyi-[a-z0-9-]*' | sort -u | sed 's/^/  /'"

  etapa "frontend e API"
  remoto "curl -s -m 10 -o /dev/null -w '  /            -> http %{http_code}\n' http://127.0.0.1/
          curl -s -m 20 -o /dev/null -w '  /prod-api/code -> http %{http_code}\n' http://127.0.0.1/prod-api/code"

  etapa "servidor de midia"
  remoto "curl -s -m 10 'http://127.0.0.1:8092/index/api/getServerConfig?secret=hxkj_zlm' | head -c 60; echo"

  etapa "alcance dos dispositivos a partir do host remoto"
  remoto 'for t in 172.25.253.100:7730 172.25.253.100:7732 172.25.253.108:8000 172.25.0.28:37777 172.25.0.28:37755; do
            h=${t%:*}; p=${t#*:}
            if timeout 5 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null; then echo "  $t ABERTO"; else echo "  $t FECHADO"; fi
          done'
}

case "${1:-tudo}" in
  enviar)  fase_enviar ;;
  buildar) fase_buildar ;;
  subir)   fase_subir ;;
  validar) fase_validar ;;
  tudo)    fase_enviar; fase_buildar; fase_subir; fase_validar ;;
  *) echo "uso: $0 {enviar|buildar|subir|validar|tudo}" >&2; exit 2 ;;
esac
echo
echo "== fim =="
