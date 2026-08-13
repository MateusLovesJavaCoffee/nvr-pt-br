# COMO RODAR — QS NVR em PT-BR

Duas instalações existem hoje: a **máquina de trabalho** (Windows, `172.25.0.38`) e a
**máquina de operação** (Linux, `172.25.0.67`, 28 núcleos e 31 GB). A de operação é a que
deve ficar ligada; a de trabalho serve para desenvolver.

## Acesso rápido

| Item | Máquina de operação | Máquina de trabalho | Credencial |
|---|---|---|---|
| **Aplicação** | http://172.25.0.67 | http://localhost | `admin` / `admin123` |
| Gateway (API) | `172.25.0.67:8080` | `localhost:8080` | — |
| ZLMediaKit (API) | `172.25.0.67:8092` | `localhost:8092` | secret `hxkj_zlm` |
| Nacos (console) | http://172.25.0.67:8848/nacos | http://localhost:8848/nacos | sem auth |
| MySQL | `:3306` | `:3306` | `root` / `haoxin` |
| Redis | `:6379` | `:6379` | senha `123456` |

> Segundo usuário de teste: `qsnvr` / `admin123`.

---

## Subir tudo

```bash
docker compose -f infra/docker-compose.yml up -d
```

O frontend é servido por **nginx** (serviço `ui`), a partir de `ruoyi-qs-nvr-ui/dist`. Não é
mais necessário deixar `npm run dev` aberto. Se o `dist` não existir ainda:

```bash
cd ruoyi-qs-nvr-ui && npm run build:prod
```

**A primeira subida é lenta** (3 a 5 minutos por módulo Java na máquina Windows; bem mais
rápido na de operação). Pronto quando os serviços aparecerem no Nacos:

```bash
curl -s 'http://127.0.0.1:8848/nacos/v1/ns/service/list?pageNo=1&pageSize=50' | grep -o 'ruoyi-[a-z0-9-]*' | sort -u
```

Esperado: `ruoyi-auth`, `ruoyi-dahua`, `ruoyi-gateway`, `ruoyi-haikang`, `ruoyi-job`,
`ruoyi-onvif`, `ruoyi-qs`, `ruoyi-system`, `ruoyi-zlm` — nove.

Acompanhar:

```bash
docker compose -f infra/docker-compose.yml logs -f gateway auth system qs zlm job
```

## Derrubar

```bash
docker compose -f infra/docker-compose.yml down          # mantém o banco
docker compose -f infra/docker-compose.yml down -v       # apaga o banco (recria o seed PT-BR)
```

---

## O que precisa estar ligado para o sistema funcionar

Três coisas não são óbvias e, se faltarem, o sistema fica silenciosamente quebrado:

1. **O módulo `job`.** Os beans `qsDeviceTask`, `haiKangTask`, `daHuaTask`, `recordPlanTask` e
   `cloudRecordTask` vivem nele. Sem ele, `device_status` fica preso em `OFFLINE`, e `OFFLINE`
   **bloqueia** qualquer reprodução (B-024).
2. **As tarefas habilitadas** em `sys_job`. O seed vem com todas pausadas (`status='1'`):

   ```bash
   docker exec qsnvr-mysql mysql -uroot -phaoxin -e \
     "USE \`ry-cloud\`; UPDATE sys_job SET status='0' WHERE job_id IN (100,102,103,104,105,106);"
   docker restart qsnvr-job
   ```
3. **A escuta de alarme** dos SDKs, já ligada nos argumentos do compose
   (`--haikang.enable-alarm-listen=true`, `--dahua.enable-alarm-listen=true`). O seed do Nacos
   traz `false` (B-029).

> **Depois de cadastrar dispositivos, reinicie `haikang` e `dahua`.** O casamento do alarme
> com o dispositivo usa um mapa em memória preenchido no login do SDK; dispositivo cadastrado
> depois do módulo subir tem seus alarmes descartados até o próximo login (B-032).

---

## Cadastrar os dispositivos

```bash
bash infra/cadastrar-dispositivos.sh   # 3 dispositivos por SDK (PTZ, gravação do gravador)
bash infra/cadastrar-rtsp.sh           # 2 Hikvision + os 16 canais do NVR Intelbras, por RTSP
```

O NVR Hikvision precisa de `channel=33`: gravadores Hikvision numeram canal IP a partir do 33,
não do 1 (B-016).

```bash
docker exec qsnvr-mysql mysql -uroot -phaoxin -e \
  "USE \`ry-cloud\`; UPDATE qs_device SET channel=33 WHERE device_name='NVR Hikvision';"
```

---

## Verificar que está funcionando

```bash
bash infra/testar-ao-vivo.sh 41 42 43        # ao vivo por RTSP, com prova de bytes de vídeo
bash infra/medir-estabilidade.sh 300 43 44 45 46   # teardowns de sessão RTSP num período
bash infra/validar-funcionalidades.sh        # roteiro completo
```

`testar-ao-vivo.sh` não confia no `code=200`: ele **baixa bytes** da URL que o navegador vai
consumir. Sem bytes, não há vídeo, independente do que a API responda.

---

## Serviços

| Container | Porta host | Função |
|---|---|---|
| `qsnvr-ui` | 80 | nginx: frontend + proxy `/prod-api` → gateway |
| `qsnvr-mysql` | 3306 | MySQL 5.7 — `ry-cloud`, `ry-config`, `ry-seata` |
| `qsnvr-redis` | 6379 | token, captcha, cache de dicionário e de parâmetro |
| `qsnvr-nacos` | 8848, 9848-9849 | registro + configuração (34 configs) |
| `qsnvr-zlm` | 8092, 1935, 554, 10000, 8000/udp | ZLMediaKit |
| `qsnvr-gateway` | 8080 | gateway (captcha, roteamento, XSS) |
| `qsnvr-auth` | 9200 | autenticação |
| `qsnvr-system` | 9201 | usuários, perfis, menus, dicionários, logs |
| `qsnvr-qs` | 9205 | dispositivos, alarmes, snapshots, regiões, grupos |
| `qsnvr-zlm-svc` | 8090 | servidores de mídia, gravações, planos |
| `qsnvr-job` | 9203 | tarefas agendadas (status, plano de gravação, limpeza) |
| `qsnvr-haikang` | 9206 | SDK Hikvision |
| `qsnvr-dahua` | 9207 | SDK Dahua/Intelbras |
| `qsnvr-onvif` | 9208 | ONVIF |

**Não subidos:** `haikang-isup`, `gb28181`, `jt1078`, `gen`, `file`, `monitor`. Telas que
dependem deles carregam, mas as chamadas falham com erro tratado, em PT-BR.

---

## Endereço de mídia: o único valor que muda ao trocar de máquina

`infra/.env`:

```
MEDIA_STREAM_IP=172.25.0.38
```

Esse IP entra **dentro** das URLs de vídeo que o navegador abre. Não pode ser `zlmediakit`
(nome interno do Docker, irresolvível fora dela) nem `127.0.0.1` (funcionaria só no navegador
da própria máquina). Ao trocar de host, ajuste aqui e regenere o seed:

```bash
MEDIA_STREAM_IP=<novo ip> python infra/gerar-init.py
```

Se o banco já existe, atualize também a linha do servidor de mídia:

```bash
docker exec qsnvr-mysql mysql -uroot -phaoxin -e \
  "USE \`ry-cloud\`; UPDATE zlm_media_server SET stream_ip='<novo ip>', sdp_ip='<novo ip>' WHERE id='hxkj_zlm';"
docker restart qsnvr-zlm-svc
```

---

## Recompilar depois de mexer no backend

```bash
cd ruoyi-qs-nvr
mvn -o -pl ruoyi-modules/ruoyi-zlm -am -DskipTests package
docker compose -f ../infra/docker-compose.yml up -d --force-recreate zlm
```

Use `--force-recreate`, não `restart`: o jar é substituído no disco e um `restart` pode
carregar o arquivo pela metade (aparece como `ClassNotFoundException` de classe do logback).

No Windows, exporte o JDK 17 antes:

```bash
export JAVA_HOME="C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot"
export PATH="/c/tools/apache-maven-3.9.9/bin:$PATH"
```

## Recriar o banco em PT-BR

```bash
python i18n/aplicar-traducao.py --alvo sql
python i18n/corrigir-seed-rtsp-port.py
python infra/gerar-init.py
docker compose -f infra/docker-compose.yml down -v
docker compose -f infra/docker-compose.yml up -d
```

**Sempre confira a carga do seed num banco limpo** — banco existente não executa os scripts de
init e esconde erro de SQL por completo (foi assim que B-031 passou desapercebido):

```bash
docker logs qsnvr-mysql 2>&1 | grep -E 'ERROR [0-9]+ \('        # espera vazio
docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e \
  "SELECT table_schema, COUNT(*) FROM information_schema.tables WHERE table_schema LIKE 'ry-%' GROUP BY table_schema;"
# espera: ry-cloud 45, ry-config 13
```

---

## Máquina de operação (172.25.0.67)

Acesso por chave SSH (`iris@172.25.0.67`). Ferramentas instaladas sem privilégio em
`~/opt`: Maven 3.9.9, JDK 17 (`~/opt/jdk17`) e Node 20 (`~/opt/node20`). O Java 21 e o Node 18
do sistema continuam sendo o default, então o build precisa exportar:

```bash
export JAVA_HOME=$HOME/opt/jdk17
export PATH="$JAVA_HOME/bin:$HOME/opt/node20/bin:$PATH"
```

Ciclo completo de migração/atualização:

```bash
bash infra/migrar-para-remoto.sh enviar     # transfere o fonte
bash infra/migrar-para-remoto.sh buildar    # compila backend e frontend lá
bash infra/migrar-para-remoto.sh subir      # gera o seed e sobe
bash infra/migrar-para-remoto.sh validar    # confere
```

Detalhes de ambiente em `infra/RELATORIO-REMOTO.md`. `sudo` naquela máquina exige senha
interativa, então nada foi instalado via `apt`.

---

## Notas de ambiente

- **Os módulos Java rodam em container, não no host Windows.** O JDK 17 no Windows não
  consegue abrir o `Selector` (`PipeImpl` usa AF_UNIX e falha com *Unable to establish loopback
  connection*). Em container Linux o problema não existe. Ver DECISION-LOG D-026.
- **`hook.alive_interval` do `infra/zlm/config.ini` precisa continuar em `10`.** O módulo `zlm`
  compara esse valor com o que o ZLM reporta e **reinicia** o ZLM quando divergem; como o
  arquivo é bind mount, o valor empurrado não sobrevive ao restart e o ciclo não termina
  (B-022 / D-043).
- **Gravação:** segmento de 5 minutos (`record.fileSecond=300`). O default do ZLM é 3600, que
  significa perder uma hora de vídeo se um arquivo corromper.
- **Alarme repetido** é suprimido por 60 s por `(dispositivo, canal, tipo)`
  (`qs.alarm.janela-supressao-segundos`, `0` desliga). Sem isso, um canal com perda de sinal
  gera ~83 mil linhas por dia (B-030).
- **Mapa:** Leaflet + tiles do OpenStreetMap, tudo por npm, sem CDN. O centro é o parâmetro de
  sistema `sys.map.param`, no formato `lng,lat,zoom` (hoje Ponta Grossa-PR). Depois de alterar,
  limpe o cache: `docker exec qsnvr-redis redis-cli -a 123456 DEL sys_config:sys.map.param`.

---

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| `This stream already exists` e o dispositivo nunca reproduz | Proxy órfão no ZLM. `delStreamProxy` com a chave `__defaultVhost__/<app>/<deviceCode>` |
| Tela preta com a API respondendo `code=200` | `stream_ip` apontando para nome interno do Docker. Ver a seção de endereço de mídia |
| Todo dispositivo `OFFLINE` | Módulo `job` fora do ar ou tarefas pausadas |
| Alarme não aparece | Dispositivo cadastrado depois do módulo de SDK subir. Reinicie `haikang` e `dahua` |
| Plano de gravação "dá certo" e não grava | Verifique se está com o jar atual: são duas correções distintas no mesmo caminho (B-026) |
| Nacos em laço com `No DataSource set` | `ry-config` sem tabelas: algum script de init falhou antes. Ver a seção de recriar o banco |
| `mvn` reclamando de `JAVA_HOME` | O `JAVA_HOME` do sistema aponta para um JRE que não existe mais. Exporte o do JDK 17 |
