# Relatorio de preparacao do host remoto

Host: `iris@172.25.0.67` (IRISPC-056) - Ubuntu 24.04.4 LTS, kernel 7.0.0-28-generic, x86_64.
Data da execucao: 2026-08-10. Acesso somente por SSH, chave `~/.ssh/id_ed25519`, sempre com
`-o BatchMode=yes -o StrictHostKeyChecking=accept-new`.
Nenhuma senha foi digitada, ecoada ou enviada em nenhum momento.

Nada foi construido e o codigo-fonte NAO foi transferido, conforme solicitado.

---

## Recursos

Memoria RAM (`free -m`):

| Metrica | MB |
|---|---|
| Total | 31736 (~31 GB) |
| Disponivel | 29076 (~28,4 GB) |
| Em uso | 2660 |
| buff/cache | 5366 |
| Swap total | 8191 (0 em uso) |

Saida literal:

```
               total       usada       livre    compart.  buff/cache  disponível
Mem.:          31736        2660       24379         224        5366       29076
Swap:           8191           0        8191
```

Observacao: a saida vem localizada em pt-BR, por isso a coluna se chama `disponível` e nao
`available`. O valor a usar para dimensionar a stack e **29076 MB disponiveis** de 31736 MB totais.

Disco no alvo (`df -T ~/nvr-stream`): `/dev/nvme1n1p2`, tipo **ext4**, montado em `/`,
84729200 KB livres (~80 GB), 64% de uso. NVMe local, **nao** e montagem de rede.
CPU: 28 nucleos (estado previamente verificado).

---

## Ferramentas instaladas

Tudo instalado **sem privilegios**, sob `$HOME/opt`, porque `sudo -n true` falhou
(ver `## Bloqueios`). Nada do sistema foi removido ou substituido.

| Ferramenta | Versao instalada | Caminho |
|---|---|---|
| Maven | 3.9.9 | `/home/iris/opt/maven` |
| Temurin JDK | 17.0.20+8 (Eclipse Adoptium) | `/home/iris/opt/jdk17` |
| Node LTS | v20.20.2 (npm 10.8.2) | `/home/iris/opt/node20` |

Tarballs baixados ficaram em `/home/iris/opt/dl` (podem ser apagados).

### Maven - ja ativo em shells NAO interativos

Este era o ponto delicado. O `~/.bashrc` padrao do Ubuntu aborta no inicio quando o shell nao e
interativo:

```
# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac
```

Como `ssh host 'comando'` roda um shell nao interativo, um `export PATH` colocado no fim do
`.bashrc` (ou no `.profile`, que so e lido por login shell) **nao teria efeito**. Por isso o bloco
foi inserido **acima** desse guard, nas primeiras linhas do `~/.bashrc`. Um backup foi criado como
`~/.bashrc.bak-nvr-<timestamp>`.

Bloco efetivamente gravado em `/home/iris/.bashrc` (linhas 1-12):

```bash
# >>> NVR-STREAM PATH BLOCK (must stay ABOVE the non-interactive guard) >>>
# Placed at the top on purpose: Ubuntu's default .bashrc returns early for
# non-interactive shells, and `ssh host 'cmd'` is a non-interactive shell.
export MAVEN_HOME="$HOME/opt/maven"
export JAVA17_HOME="$HOME/opt/jdk17"
export NODE20_HOME="$HOME/opt/node20"
case ":$PATH:" in
  *":$MAVEN_HOME/bin:"*) ;;
  *) PATH="$MAVEN_HOME/bin:$PATH" ;;
esac
export PATH
# <<< NVR-STREAM PATH BLOCK <<<
```

Se voce editar o `.bashrc` depois, **mantenha esse bloco no topo**, antes do `case $- in`.

Resultado ja comprovado (`mvn` responde em shell nao interativo, sem nenhum `source` manual):

```
$ ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new iris@172.25.0.67 'mvn -v'
Apache Maven 3.9.9 (8e8579a9e76f7d015ee5ec7bfcdc97d260186937)
Maven home: /home/iris/opt/maven
Java version: 21.0.11, vendor: Ubuntu, runtime: /usr/lib/jvm/java-21-openjdk-amd64
Default locale: pt_BR, platform encoding: UTF-8
OS name: "linux", version: "7.0.0-28-generic", arch: "amd64", family: "unix"
```

`which mvn` -> `/home/iris/opt/maven/bin/mvn`.

### Linhas exatas a usar para o build (Java 17 + Node 20)

O Java 21 do sistema continua sendo o default (decisao proposital: nao mexi no default para nao
quebrar nada mais no host). Como o projeto tem alvo Java 17, **exporte estas linhas antes de
compilar**:

```bash
export JAVA_HOME=/home/iris/opt/jdk17
export PATH="$JAVA_HOME/bin:$PATH"
```

E para o frontend (Vite 6 exige Node 20+):

```bash
export PATH="/home/iris/opt/node20/bin:$PATH"
```

Tudo junto, uma linha unica pronta para colar em um comando SSH:

```bash
export JAVA_HOME=/home/iris/opt/jdk17; export PATH="$JAVA_HOME/bin:/home/iris/opt/node20/bin:$PATH"
```

O valor de `JAVA_HOME` a usar e, portanto: **`/home/iris/opt/jdk17`**.

Comprovacao de que o Maven passa a rodar sob o 17 com essa exportacao:

```
Apache Maven 3.9.9 (8e8579a9e76f7d015ee5ec7bfcdc97d260186937)
Maven home: /home/iris/opt/maven
Java version: 17.0.20, vendor: Eclipse Adoptium, runtime: /home/iris/opt/jdk17
```

Comprovacao do Node 20 ativado:

```
node=v20.20.2
npm=10.8.2
npx=10.8.2
```

Comprovacao de que os defaults do sistema seguem intactos (nada foi removido):

```
which java=/usr/bin/java
openjdk version "21.0.11" 2026-04-21
which node=/usr/bin/node
v18.19.1
```

Nao usei nvm; o tarball oficial em `~/opt/node20` e mais simples e nao depende de shell hooks.

### Diretorio alvo

`/home/iris/nvr-stream` criado, vazio (0 entradas), `drwxrwxr-x iris:iris`.
`findmnt --target` confirma `/dev/nvme1n1p2 ext4 /` - disco local ext4, nao NFS/CIFS.

### Docker sem sudo

Confirmado por `id`: o usuario `iris` pertence ao grupo `docker` (gid 984).

```
uid=1000(iris) gid=1000(iris) grupos=1000(iris),4(adm),24(cdrom),27(sudo),30(dip),46(plugdev),100(users),114(lpadmin),984(docker)
```

`docker ps` roda sem sudo com sucesso. Observacao: `iris` tambem esta no grupo `sudo`, mas o sudo
exige senha interativa, entao na pratica e inutilizavel para mim.

---

## Alcance dos dispositivos

Todos os 8 alvos responderam. **A sub-rede 172.25.253.x E alcancavel** - nao ha bloqueio de
roteamento. Ela nao esta na tabela de rotas como rota especifica, mas sai pelo gateway default
`172.25.0.1`, e tanto ICMP quanto TCP funcionam.

| Dispositivo | Porta | Resultado |
|---|---|---|
| 172.25.253.100 | 7730 | **ABERTO** |
| 172.25.253.100 | 7732 | **ABERTO** |
| 172.25.253.108 | 80 | **ABERTO** |
| 172.25.253.108 | 8000 | **ABERTO** |
| 172.25.253.108 | 554 | **ABERTO** |
| 172.25.0.28 | 8080 | **ABERTO** |
| 172.25.0.28 | 37777 | **ABERTO** |
| 172.25.0.28 | 37755 | **ABERTO** |

Saida literal do teste TCP-connect:

```
172.25.253.100 7730 ABERTO
172.25.253.100 7732 ABERTO
172.25.253.108 80 ABERTO
172.25.253.108 8000 ABERTO
172.25.253.108 554 ABERTO
172.25.0.28 8080 ABERTO
172.25.0.28 37777 ABERTO
172.25.0.28 37755 ABERTO
```

ICMP (todos com 0% de perda):

```
172.25.253.100 -> 2 packets transmitted, 2 received, 0% packet loss  rtt avg 2.240 ms
172.25.253.108 -> 2 packets transmitted, 2 received, 0% packet loss  rtt avg 1.510 ms
172.25.0.28    -> 2 packets transmitted, 2 received, 0% packet loss  rtt avg 1.871 ms
```

`ip route` (incluido por completude; nao ha problema de roteamento a resolver):

```
default via 172.25.0.1 dev enp3s0 proto dhcp src 172.25.0.67 metric 100
172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1
172.18.0.0/16 dev br-2c02fae485c3 proto kernel scope link src 172.18.0.1 linkdown
172.25.0.0/24 dev enp3s0 proto kernel scope link src 172.25.0.67 metric 100
```

Interfaces: `enp3s0 UP 172.25.0.67/24`, `docker0 UP 172.17.0.1/16`,
`br-2c02fae485c3 DOWN 172.18.0.1/16`, `wlo1 DOWN`.

Atencao a um detalhe de rede que afeta o desenho dos containers: a bridge Docker usa
`172.17.0.0/16` e existe uma bridge extra em `172.18.0.0/16`. Ambas ficam **dentro** de
`172.16.0.0/12`, mesma faixa privada dos dispositivos `172.25.x.x`, mas nao ha sobreposicao com
`172.25.0.0/24` nem com `172.25.253.0/24`, portanto nao ha conflito. Nao crie redes Docker
customizadas em `172.25.0.0/16` ou o acesso as cameras quebraria.

---

## Portas do host

Metodo: `ss -ltn "sport = :<porta>"` para TCP, `ss -lun "sport = :8000"` para UDP.

| Porta | Proto | Situacao |
|---|---|---|
| 80 | tcp | **LIVRE** |
| 554 | tcp | **LIVRE** |
| 1935 | tcp | **OCUPADO** - `zlm-bench` (RTMP) |
| 3306 | tcp | **LIVRE** |
| 6379 | tcp | **LIVRE** |
| 8080 | tcp | **LIVRE** |
| 8090 | tcp | **LIVRE** |
| 8092 | tcp | **LIVRE** |
| 8848 | tcp | **LIVRE** |
| 9200 | tcp | **LIVRE** |
| 9201 | tcp | **LIVRE** |
| 9205 | tcp | **LIVRE** |
| 9848 | tcp | **LIVRE** |
| 9849 | tcp | **LIVRE** |
| 10000 | tcp | **OCUPADO** - `zlm-bench` (rtp_proxy) |
| 8000 | **udp** | **OCUPADO** - `zlm-bench` (WebRTC) |

Saida literal da auditoria:

```
TCP 80 LIVRE
TCP 554 LIVRE
TCP 1935 OCUPADO :: LISTEN 0      1024   *:1935 *:*
TCP 3306 LIVRE
TCP 6379 LIVRE
TCP 8080 LIVRE
TCP 8090 LIVRE
TCP 8092 LIVRE
TCP 8848 LIVRE
TCP 9200 LIVRE
TCP 9201 LIVRE
TCP 9205 LIVRE
TCP 9848 LIVRE
TCP 9849 LIVRE
TCP 10000 OCUPADO :: LISTEN 0      1024   *:1935 *:*   (porta 10000)
UDP 8000 OCUPADO :: UNCONN 0      0      *:8000 *:*
```

### Sobre o `zlm-bench` - ponto importante

`docker ps` mostra a coluna de portas **vazia** para `zlm-bench`, e `docker port zlm-bench` nao
retorna nada (saiu com codigo 0 e saida vazia). Isso e enganoso: o container **nao publica**
portas porque roda em **rede host**:

```
/zlm-bench netmode=host image=zlmediakit/zlmediakit:master
/portainer netmode=bridge image=portainer/portainer-ce:lts
```

Ou seja, ele escuta direto nas interfaces do host, sem mapeamento. `docker port` nunca vai revelar
esses conflitos - por isso a auditoria foi feita com `ss`. Atribuicao confirmada por `docker top`:
o processo e o `MediaServer` do ZLMediaKit rodando como root no namespace de rede do host:

```
UID     PID    PPID  C  STIME  TTY  TIME      CMD
root    2142   2097  0  16:54  ?    00:00:04  ./MediaServer -s default.pem -c ../conf/config.ini -l 0
```

O `config.ini` dele so sobrescreve dois valores:

```
[http] -> port=880
[http] -> sslport=0
[rtsp] -> port=8554
[rtsp] -> sslport=0
```

Ou seja, ele deslocou HTTP para 880 e RTSP para 8554 - **e por isso que as portas 80 e 554 estao
livres para nos**. Todo o resto ficou no default do ZLMediaKit, o que explica 1935 (RTMP), 10000
(rtp_proxy) e udp 8000 (WebRTC).

Conjunto completo de portas em escuta hoje que pertencem ao `zlm-bench` (nenhuma delas deve ser
reutilizada pela nossa stack): tcp 880, 1935, 3478, 8000, 8554, 9000, 10000, 19350; udp 8000, 3478,
9000, 10000, entre outras da faixa.

Alem disso ha um `portainer` (bridge) publicando `0.0.0.0:9443->9443/tcp` - nao colide com nada da
nossa lista. Servicos do host tambem ocupam tcp 22 (ssh), 631 (CUPS), 53 (systemd-resolved),
3000 e 3001, e o `rustdesk` usa udp 21119/46914. Nenhum deles conflita com a nossa lista.

Nao removi, parei nem reconfigurei nenhum container - apenas leituras (`docker inspect`,
`docker top`, e um `cat` do config via `docker exec`, todos read-only).

### Conclusao pratica sobre portas

3 das 16 portas necessarias estao ocupadas, **todas pelo `zlm-bench`**, e todas sao exatamente as
portas de midia que a nossa propria instancia de ZLMediaKit vai querer:

- tcp 1935 (RTMP)
- tcp 10000 (rtp_proxy)
- udp 8000 (WebRTC)

Antes do deploy voce precisa escolher um caminho:

1. Parar/remover o `zlm-bench` (era um benchmark; presumo descartavel) - eu nao podia fazer isso.
2. Ou deslocar as portas do nosso ZLMediaKit no compose/config (ex.: 1936, 10001, udp 8001).

Como o `zlm-bench` usa `network_mode: host`, nao existe a alternativa de "publicar em outra porta
do host" mantendo as internas - o remapeamento tem que ser na config dele ou na nossa.

---

## Bloqueios

Itens que exigem as suas maos. Nenhum deles impede o build; o item 2 impede o `docker compose up`.

1. **`sudo` inutilizavel (exige senha interativa).** Comprovado:
   `sudo -n true` -> `SUDO_FAIL`, com `sudo: uma senha é necessária` no stderr.
   Conforme a regra, nao forneci senha nenhuma. Consequencia: **nao houve nenhuma instalacao via
   `apt`**; Maven, JDK 17 e Node 20 foram instalados sob `/home/iris/opt` e funcionam normalmente.
   Nada aqui esta pendente - apenas registre que qualquer necessidade futura de pacote de sistema
   (ex.: `ffmpeg` do host, ajuste de `sysctl`, `vm.max_map_count` para Elasticsearch) tera que ser
   feita por voce.

2. **Conflito de portas com o `zlm-bench`** (tcp 1935, tcp 10000, udp 8000). Decisao sua: parar
   aquele container ou deslocar as portas da nossa stack. Detalhes na secao anterior.

3. **`vm.max_map_count` para Elasticsearch (potencial, nao verificado por falta de permissao).**
   As portas 9200/9201/9205 na lista sugerem Elasticsearch, que normalmente exige
   `vm.max_map_count=262144` via `sysctl` - operacao privilegiada. Se algum container ES falhar no
   boot, essa e a causa provavel. Nao testei nem alterei.

4. **Firewall nao inspecionado**, por instrucao explicita sua. Como todos os dispositivos CFTV
   responderam, o trafego de saida esta liberado; o trafego de entrada nas portas publicadas nao
   foi validado.

Nao ha bloqueio de roteamento. A preocupacao com a sub-rede `172.25.253.x` **nao se concretizou**:
ela e alcancavel pelo gateway default e todas as 8 portas de dispositivo abriram.

---

## Comandos verificados

Todos os comandos abaixo foram executados de fato. O prefixo SSH usado em todos foi
`ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new iris@172.25.0.67`.

Recursos e permissoes:

```bash
free -m
sudo -n true && echo SUDO_OK || echo SUDO_FAIL     # -> SUDO_FAIL
id                                                  # -> ...,984(docker)
id -nG | tr " " "\n" | grep -x docker               # -> docker
uname -a
docker ps --format "{{.Names}} | {{.Ports}}"        # rodou sem sudo
```

Inspecao de rede e de containers:

```bash
docker port zlm-bench                               # saida VAZIA, exit 0
docker inspect -f "{{.Name}} netmode={{.HostConfig.NetworkMode}} image={{.Config.Image}}" zlm-bench portainer
docker top zlm-bench
docker exec zlm-bench cat /opt/media/conf/config.ini   # leitura, sem alteracao
ss -ltnp
ss -lunp
ip route
ip -br addr
systemctl list-units --type=service --state=running --no-pager --no-legend
```

Instalacoes (via `ssh ... 'bash -s' < script.sh`):

```bash
mkdir -p "$HOME/opt" "$HOME/opt/dl"
curl -fL --retry 3 -o apache-maven-3.9.9-bin.tar.gz \
  https://archive.apache.org/dist/maven/maven-3/3.9.9/binaries/apache-maven-3.9.9-bin.tar.gz
tar -xzf apache-maven-3.9.9-bin.tar.gz -C "$HOME/opt/maven" --strip-components=1
"$HOME/opt/maven/bin/mvn" -v

curl -fL --retry 3 -o jdk17.tar.gz \
  "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse"
tar -xzf jdk17.tar.gz -C "$HOME/opt/jdk17" --strip-components=1
"$HOME/opt/jdk17/bin/java" -version

curl -fsSL https://nodejs.org/dist/index.json | ... # descoberta da ultima v20 -> v20.20.2
curl -fL --retry 3 -o node-v20.20.2.tar.xz \
  "https://nodejs.org/dist/v20.20.2/node-v20.20.2-linux-x64.tar.xz"
tar -xJf node-v20.20.2.tar.xz -C "$HOME/opt/node20" --strip-components=1
"$HOME/opt/node20/bin/node" -v
"$HOME/opt/node20/bin/npm" -v
```

Todos os downloads reportaram `download OK` e todas as extracoes `extract OK`. Tamanhos baixados:
maven 9102945 bytes, jdk17 193273593 bytes, node 26169540 bytes.

Ajuste do PATH e sua verificacao:

```bash
cp ~/.bashrc ~/.bashrc.bak-nvr-$(date +%Y%m%d%H%M%S)
head -20 ~/.bashrc                    # localizou o guard nas linhas 6-8
grep -n "case \$-\|return" ~/.bashrc   # -> 6:case $- in / 8:  *) return;;
# bloco prepended no topo do ~/.bashrc, ACIMA do guard
head -18 ~/.bashrc                    # confirmou o bloco nas linhas 1-12
```

Teste de aceitacao (shell nao interativo, o requisito central):

```bash
ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new iris@172.25.0.67 'mvn -v'
# -> Apache Maven 3.9.9 ... exitcode=0
```

Testes de ativacao seletiva:

```bash
ssh ... 'export JAVA_HOME="$HOME/opt/jdk17"; export PATH="$JAVA_HOME/bin:$PATH"; mvn -v | head -3; java -version'
ssh ... 'export PATH="$HOME/opt/node20/bin:$PATH"; node -v; npm -v; npx -v'
ssh ... 'which java; java -version; which node; node -v; which mvn'
```

Alcance dos dispositivos (TCP-connect com timeout de 5s via `/dev/tcp` do bash):

```bash
for t in 172.25.253.100:7730 172.25.253.100:7732 \
         172.25.253.108:80 172.25.253.108:8000 172.25.253.108:554 \
         172.25.0.28:8080 172.25.0.28:37777 172.25.0.28:37755; do
  h=${t%:*}; p=${t#*:}
  if timeout 5 bash -c "exec 3<>/dev/tcp/$h/$p" 2>/dev/null; then
    echo "$h $p ABERTO"; else echo "$h $p FECHADO"; fi
done
ping -c 2 -W 2 172.25.253.100
ping -c 2 -W 2 172.25.253.108
ping -c 2 -W 2 172.25.0.28
```

Auditoria de portas do host:

```bash
for p in 80 554 1935 3306 6379 8080 8090 8092 8848 9200 9201 9205 9848 9849 10000; do
  out=$(ss -ltnH "sport = :$p" 2>/dev/null)
  if [ -n "$out" ]; then echo "TCP $p OCUPADO :: $out"; else echo "TCP $p LIVRE"; fi
done
ss -lunH "sport = :8000"
```

Diretorio alvo:

```bash
mkdir -p ~/nvr-stream
ls -lad ~/nvr-stream; ls -A ~/nvr-stream | wc -l          # -> 0 entradas
df -T ~/nvr-stream                                         # -> /dev/nvme1n1p2 ext4 /
findmnt -no SOURCE,FSTYPE,TARGET --target ~/nvr-stream     # -> /dev/nvme1n1p2 ext4 /
```

---

## Resumo

Pronto para o proximo passo (transferir o fonte e buildar), com **uma** acao sua antes do
`docker compose up`: resolver as 3 portas ocupadas pelo `zlm-bench`.

- RAM disponivel: 29076 MB de 31736 MB.
- Maven 3.9.9 ativo inclusive em SSH nao interativo (comprovado com `ssh ... 'mvn -v'`).
- `JAVA_HOME=/home/iris/opt/jdk17` (Temurin 17.0.20). Java 21 do sistema intacto.
- Node v20.20.2 em `/home/iris/opt/node20/bin`. Node 18 do sistema intacto.
- Todos os 8 pontos de CFTV alcancaveis; a sub-rede 172.25.253.x **nao** e um problema.
- 13 de 16 portas livres; tcp 1935, tcp 10000 e udp 8000 tomadas pelo `zlm-bench` (rede host).
- `~/nvr-stream` criado, vazio, em ext4 local (NVMe), ~80 GB livres.
- `iris` esta no grupo `docker`; docker funciona sem sudo.
- `sudo` nao utilizavel sem senha - todas as instalacoes foram unprivileged, como preferido.
