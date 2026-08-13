# BUGS E PROBLEMAS ENCONTRADOS

Defeitos observados durante a tradução. **Nenhum foi corrigido** — a missão proíbe alterar
lógica sem aprovação. Cada item traz evidência (arquivo e linha) e a correção sugerida.

Ordenados por severidade.

---

## B-001 · ALTA · `docker/copy.sh` aponta para arquivos que não existem

**Evidência:** `ruoyi-qs-nvr/docker/copy.sh:12-13`
```sh
cp ../sql/ry_20260402.sql ./mysql/db
cp ../sql/ry_config_20260311.sql ./mysql/db
```
Os arquivos em `sql/` são `ry-cloud.sql`, `ry-config.sql` e `ry_seata_20210128.sql`.
Linha 17 do mesmo script:
```sh
cp -r ../ruoyi-ui/dist/** ./nginx/html/dist
```
Não existe pasta `ruoyi-ui`; a pasta do frontend dentro do repositório do backend é
`ruoyi-qs-nvr-ui`.

**Efeito:** `sh copy.sh` falha silenciosamente nas cópias de SQL e do frontend. Quem segue o
caminho documentado (`copy.sh` → `deploy.sh base` → `deploy.sh modules`) sobe um MySQL **sem
schema** e um nginx **sem frontend**, e não recebe erro claro.

**Correção sugerida:** atualizar os três caminhos e adicionar `set -e` no topo do script.

---

## B-002 · ALTA · Nenhum dos scripts SQL cria seu banco de dados

**Evidência:** `sql/ry-cloud.sql:1-19` e `sql/ry-config.sql:1-19` são dumps do Navicat que
começam direto em `SET NAMES utf8mb4` / `DROP TABLE`. Nenhum tem `CREATE DATABASE` nem `USE`.
Só `sql/ry_seata_20210128.sql:3` tem (`CREATE DATABASE \`ry-seata\``).

`docker/docker-compose.yml:37` cria apenas `MYSQL_DATABASE: 'ry-cloud'`, e o
`docker/mysql/dockerfile` joga **todos** os `.sql` em `/docker-entrypoint-initdb.d/`. Resultado:
os dois scripts rodam contra `ry-cloud`, e as tabelas do Nacos (`config_info` etc.) são criadas
no banco errado — enquanto `docker/nacos/conf/application.properties:3` aponta para
`jdbc:mysql://ruoyi-mysql:3306/ry-config`, que nunca é criado.

**Efeito:** Nacos não sobe (banco inexistente), e o `ry-cloud` fica poluído com tabelas do Nacos.

**Correção sugerida:** adicionar `CREATE DATABASE IF NOT EXISTS` + `USE` no topo de cada dump.
Contornado nesta missão por `infra/gerar-init.py`, que gera os wrappers.

---

## B-003 · ALTA · `sys_oper_log` do dump contém dados pessoais reais

**Evidência:** `sql/ry-cloud.sql` (versão original, commit `292e54f`) traz 1.478 `INSERT INTO
sys_oper_log`, 98 em `sys_logininfor` e 29 em `sys_job_log`. Entre os valores há o nome próprio
`王林` (39 ocorrências), IPs de rede local (`192.168.81.1`) e user-agents.

**Efeito:** qualquer instalação nova nasce com o log de operação do desenvolvedor original,
incluindo dado pessoal de terceiro. Ao distribuir o produto no Brasil, isso é tratamento de dado
pessoal sem base legal (LGPD).

**Status:** **removido** nesta missão por `i18n/preparar-sql.py` (ver `DECISION-LOG.md` D-012) —
é a única exceção à regra de "não consertar", porque manter os registros exigiria traduzi-los.

---

## B-011 · ALTA · Credenciais do seed do Nacos não batem com o `docker-compose.yml`

**Evidência:** o config `ruoyi-system-dev.yml` semeado em `sql/ry-config.sql` traz

```yaml
  redis:
    host: localhost
    port: 6379
    password: 123456
...
        master:
          url: jdbc:mysql://localhost:3306/ry-cloud?...
          username: root
          password: haoxin
```

Já `docker/docker-compose.yml:38` define `MYSQL_ROOT_PASSWORD: password`, e
`docker/redis/conf/redis.conf:1` deixa `requirepass 123456` **comentado**.

**Efeito:** subindo o ambiente pelo caminho documentado do projeto, todo módulo que usa banco
falha em `Access denied for user 'root'@'%'` e todo módulo que usa Redis falha em
`ERR Client sent AUTH, but no password is set`. O ambiente publicado é incapaz de se conectar à
configuração que ele mesmo semeia.

**Correção sugerida:** alinhar as três fontes — o ideal é parametrizar por variável de ambiente
(`${MYSQL_PASSWORD}`) no config do Nacos em vez de fixar a senha no dump.

**Contorno aplicado localmente:** `infra/docker-compose.yml` usa `haoxin` no MySQL e
`--requirepass 123456` no Redis (ver `DECISION-LOG.md` D-027).

---

## B-020 · ALTA (infra minha) · `command` como string no Compose trunca os argumentos no `&`

**Não é bug do produto — é bug da infra que eu escrevi.** Registro porque custou tempo de
diagnóstico e é uma armadilha genérica de Docker Compose.

**Evidência:** o serviço declarava

```yaml
command: >
  java -jar /app/target/ruoyi-modules-zlm.jar
  --spring.datasource.url=jdbc:mysql://mysql:3306/ry-cloud?useUnicode=true&characterEncoding=utf8&...
  --media.ip=zlmediakit
  --media.hook-ip=zlm
  --media.http-port=8092
```

e o container recebia

```json
["java","-jar","/app/target/ruoyi-modules-zlm.jar",
 "--spring.cloud.nacos.discovery.server-addr=nacos:8848", "...",
 "--spring.datasource.url=jdbc:mysql://mysql:3306/ry-cloud?useUnicode=true"]
```

O `&` da query string encerra o comando na divisão estilo shell, e **tudo depois dele é
descartado sem aviso** — inclusive os três `--media.*`.

**Efeito:** o módulo `ruoyi-zlm` continuou lendo `media.ip` do Nacos (`192.168.31.12`, a rede do
autor original), reescreveu `zlm_media_server` com esse IP e ficou em laço de
`Connect timed out`. O stream ao vivo falhava com "Nenhum nó disponível" e a causa aparente
(banco, hook, secret) não era a real.

**Correção:** `command` em forma de **lista**, um argumento por item — sem divisão por shell.

**Lição:** com `command` como string, qualquer argumento contendo `&`, `|`, `;` ou `>` é cortado
em silêncio. Em Compose, comando com URL sempre em forma de lista.

---

## B-021 · MÉDIA · CJK remanescente no módulo `ruoyi-zlm` (mensagens de resposta)

**Evidência:** `POST /zlm/streamPullPlay` respondeu

```json
{"code":-100,"msg":"无可用的节点"}
```

("Nenhum nó disponível"). O módulo `ruoyi-zlm` tinha sido coberto pelos grupos B1–B7, mas esta
mensagem escapou: `code -100` com `msg` montada por um caminho que nenhum dos padrões pegava.

**Efeito:** erro em chinês na tela ao vivo, exatamente na falha mais comum de configuração.

**Correção:** estender o grupo B8 a `ruoyi-modules/ruoyi-zlm` (mesma restrição de camada).

---

## B-018 · ALTA · Porta RTSP fixada em 554 no código

**Evidência:**
- `ruoyi-modules/ruoyi-haikang/.../HaiKangServiceImpl.java:2688` — `"rtsp://%s:%s@%s:554/..."`
- `ruoyi-modules/ruoyi-dahua/.../DaHuaServiceImpl.java:3396` — `... + ":554"`

Não existe campo de porta RTSP em `qs_device`; o campo `port` é a porta de **serviço do SDK**
(7730 no NVR, 8000 na câmera, 37777 no Dahua), que é outra coisa.

**Efeito, medido no ambiente do cliente:** o RTSP dos gravadores **não** está em 554 —
NVR Hikvision usa **7732** e o Intelbras/Dahua usa **37755**. Ambas as portas confirmadas
abertas e alcançáveis pelos containers. Como o código monta a URL com `:554`, o endpoint
`getHaiKangRtspUrlInfo` devolve uma URL que não conecta, e qualquer recurso baseado nela falha.

| Dispositivo | Porta de serviço (SDK) | Porta RTSP real |
|---|---:|---:|
| NVR Hikvision | 7730 | **7732** |
| Câmera Hikvision | 8000 | 554 |
| Intelbras/Dahua | 37777 | **37755** |

**Correção sugerida:** adicionar `rtsp_port` a `qs_device` (default 554) e usá-la nos dois
construtores de URL.

**Contorno adotado:** cadastrar cada canal também como dispositivo tipo 1 (RTSP), cuja URL
completa vai no campo `liveAddress` — aí a porta é explícita e o ZLMediaKit puxa normalmente.

---

## B-019 · ALTA · Mesmo campo `channel` usado para dois esquemas de numeração incompatíveis

**Evidência, medida no NVR DS-7616NXI-K1:**

| Uso | Numeração de D1 | Verificação |
|---|---:|---|
| Snapshot / playback via **SDK** | **33** | canal 33 → HTTP 200; canal 1 → erro 500 |
| Caminho **RTSP** `/Streaming/Channels/<n>01` | **1** (→ `101`) | `/101` → conecta; `/3301` → `DESCRIBE: 404 Not Found` |

O código usa o mesmo `device.getChannel()` nos dois casos:
`String.format(".../Streaming/Channels/%02d01", channelId)`. Com `channel = 33` (necessário para
o SDK) a URL sai `/3301`, que o NVR rejeita. Com `channel = 1` (necessário para RTSP) o snapshot
por SDK falha.

**Efeito:** em NVR Hikvision é **impossível** ter snapshot por SDK e RTSP corretos ao mesmo tempo
com um único registro de dispositivo.

**Correção sugerida:** separar os dois conceitos — guardar o canal de exibição (D1 = 1) e derivar
o canal de SDK (`32 + n`) na camada Hikvision, ou vice-versa. A conversão é conhecida e estável
para a linha NVR da Hikvision.

---

## B-015 · ALTA · URL RTSP monta usuário e senha sem codificação percentual

**Evidência:** `ruoyi-modules/ruoyi-haikang/.../HaiKangServiceImpl.java:2688`
```java
String rtspUrl = String.format("rtsp://%s:%s@%s:554/Streaming/Channels/%02d01",
    device.getUserName(), device.getPassword(), device.getIpAddress(), channelId);
```
E `ruoyi-modules/ruoyi-dahua/.../DaHuaServiceImpl.java:3396`
```java
String baseUrl = "rtsp://" + device.getUserName() + ":" + device.getPassword()
               + "@" + device.getIpAddress() + ":554";
```

**Efeito, reproduzido com dispositivo real:** a senha do ambiente do cliente termina em `@`.
O endpoint `getHaiKangRtspUrlInfo` devolveu

```
rtsp://admin:rfw280205@@172.25.253.108:554/Streaming/Channels/0101
```

Com dois `@`, o parser de URL corta o host no primeiro deles — qualquer consumidor de RTSP
falha, incluindo o ZLMediaKit ao puxar o stream. Vale para **qualquer senha** que contenha
`@`, `:`, `/`, `?` ou `#`, que são caracteres comuns em senha forte.

**Correção aplicada:** helper `encodeUserInfo()` nas duas classes, com
`URLEncoder.encode(valor, UTF_8).replace("+", "%20")` — percent-encoding correto para a parte
de userinfo. Ver `i18n/corrigir-sdk.py`.

---

## B-016 · MÉDIA · Canal padrão 1 não funciona em NVR Hikvision

**Evidência, medida no equipamento (DS-7616NXI-K1, 16 canais IP):**

| Canal usado no snapshot | Resultado |
|---:|---|
| 1 | erro 500 — falha em todos os canais |
| 2 | erro 500 |
| **33** | **200, snapshot salvo** |
| **34** | **200, snapshot salvo** |

Em NVR Hikvision os canais IP começam em **33** (D1 = 33, D2 = 34…); 1–32 são canais
analógicos, que não existem neste modelo (`analogChanNum: 0`).

**Efeito:** o formulário de cadastro sugere canal 1, então todo NVR Hikvision cadastrado pela
UI nasce com um canal inválido, e snapshot, ao vivo e reprodução falham sem explicar o motivo.

**Correção sugerida:** ao cadastrar um dispositivo tipo Hikvision SDK, consultar
`getHaiKangCameraInfo` e oferecer a lista real de canais em vez de um campo numérico livre —
o endpoint já existe e já é usado em outra tela.

**Contorno aplicado:** o NVR do ambiente foi cadastrado com `channel = 33`.

---

## B-017 · BAIXA · `cameraCount` do NVR reporta 64 canais com 57 "online"

**Evidência:** `getHaiKangCameraInfo/38` num NVR de **16** canais devolve
`cameraCount: 64`, `online: true` em 57 deles, com nomes padrão gerados pelo backend
(`Canal 2`, `Canal 3`, …) em vez dos nomes reais do equipamento.

**Efeito:** a tela de canais mostra dezenas de canais inexistentes como se estivessem online.

**Correção sugerida:** filtrar pelo resultado de `NET_DVR_GET_IPPARACFG_V40` (canais IP
efetivamente configurados) em vez de iterar o máximo teórico do modelo.

---

## B-013 · MÉDIA · Módulos usam formatos diferentes de datasource no mesmo sistema

**Evidência:** comparando os configs semeados no Nacos —

| Config | Caminho da propriedade |
|---|---|
| `ruoyi-system-dev.yml` | `spring.datasource.dynamic.datasource.master.url` (dynamic-datasource) |
| `ruoyi-qs-dev.yml` | `spring.datasource.url` (datasource simples) |
| `ruoyi-zlm-dev.yml` | `spring.datasource.url` (datasource simples) |

**Efeito:** qualquer sobrescrita de banco (variável de ambiente, `--arg`, secret de
orquestrador) tem de saber, módulo por módulo, qual das duas formas usar. Foi exatamente o que me
pegou ao containerizar: sobrescrevi só o caminho `dynamic` e `qs` e `zlm` continuaram apontando
para `localhost:3306`, falhando com `CannotGetJdbcConnectionException: Communications link
failure` em toda consulta.

**Correção sugerida:** padronizar em `dynamic-datasource` (que já é dependência de
`ruoyi-common-datasource`) ou, no mínimo, documentar a divergência.

---

## B-014 · BAIXA · Rejeições de promise não tratadas poluem o console

**Evidência:** `ruoyi-qs-nvr-ui/src/utils/request.ts:100`
```ts
} else if (code === 500) {
  ElMessage({ message: msg, type: 'error' })
  return Promise.reject(new Error(msg))
}
```
Vários `.then()` de tela não têm `.catch()`, então cada erro de API gera
`Uncaught (in promise) Error: <msg>` no console do navegador.

**Efeito:** cosmético — o toast de erro **é** exibido ao usuário. Mas o console fica cheio de
stack traces, o que dificulta depurar problemas reais.

**Correção sugerida:** ou tratar no interceptor (não rejeitar depois de já exibir o toast), ou
adicionar `.catch()` nos consumidores. Padrão herdado do RuoYi.

---

## B-012 · MÉDIA · `splitpanes` ignora `size` e divide os panes 50/50

**Evidência:** `src/views/system/user/index.vue:6` e `:52` declaram
```html
<pane size="16"> ... </pane>
<pane size="84"> ... </pane>
```
O componente emite corretamente `style="width: 16%"` e `style="width: 84%"` nos elementos
`.splitpanes__pane`, mas **os dois renderizam com a mesma largura**. Medido no navegador em
`/system/user`, viewport 1280: container `.splitpanes--vertical` = 1020px, panes = **507px e
507px**.

Teste que isola o problema (executado no console da página):

| Estilo aplicado | Larguras resultantes |
|---|---|
| (nenhum — baseline) | 507 / 507 |
| `flex-shrink: 0` | 1020 / 1020 |
| `flex: 0 0 auto` | 1020 / 1020 |
| `flex-basis: auto` + `flex-grow/shrink: 0` | 1020 / 1020 |
| **`flex: 0 0 <o width inline>`** | **163 / 857** ✅ |

Ou seja, o `width` inline não entra no cálculo do flex; só funciona quando escrito como
`flex-basis`.

**Efeito:** todas as telas de árvore + conteúdo perdem metade da largura útil —
`system/user`, `qs/common/region`, `qs/common/group`, `qs/live`, `qs/map`,
`zlm/recordPlayback`, `zlm/deviceRecordPlayback`. Com a tabela em chinês ainda dava para
trabalhar; em português a tabela de usuários precisa de 925px e recebia 485px.

**Correção sugerida:** no componente (ou num wrapper), emitir `flex-basis` em vez de `width`.

**Contorno aplicado:** teto de 300px no pane da árvore via CSS (`DECISION-LOG.md` D-030). Sobe a
área da tabela de 485px para 692px sem mexer na dependência.

---

## B-004 · MÉDIA · Token de API de terceiro versionado no repositório

**Evidência:** `ruoyi-qs-nvr-ui/index.html:14`
```html
<script src="http://api.tianditu.gov.cn/api?v=4.0&tk=45bcf1e117a1e74f6b0815dc881ced18"></script>
```

**Efeito:** três problemas em um. (1) Chave de API de terceiro exposta publicamente. (2) `http://`
puro — sob HTTPS o navegador bloqueia como mixed content e o mapa simplesmente não carrega.
(3) O script é carregado em **toda** página, não só na tela de mapa.

**Correção sugerida:** mover a chave para variável de ambiente, usar `https://`, e carregar o
script sob demanda apenas na rota do mapa. A troca do provedor é assunto separado
(`DECISION-LOG.md` D-010).

---

## B-005 · MÉDIA · `zlm_media_server` seed com IP da rede do autor

**Evidência:** `sql/ry-cloud.sql:3067` (numeração original)
```sql
INSERT INTO `zlm_media_server` VALUES ('hxkj_zlm', '192.168.31.12', '192.168.31.12',
  '192.168.31.12', '192.168.31.12', 8092, 443, 1935, 0, 10000, 554, ... 'hxkj_zlm', 'zlm', ...);
```
E em `sql/ry-config.sql`, os configs do Nacos têm `hook-ip: 192.168.1.200` e
`hook-ip: 192.168.31.12` fixos.

**Efeito:** instalação nova aponta o servidor de mídia para um IP inexistente. Nenhuma tela de
vídeo funciona até alguém descobrir e editar o registro. O secret `hxkj_zlm` também é fixo.

**Correção sugerida:** deixar o seed em `127.0.0.1` e o secret como valor gerado na primeira
subida. Contornado localmente em `infra/mysql-init/03-ambiente-local.sql` (fora dos SQL
versionados).

---

## B-006 · MÉDIA · `docker-compose.yml` sobrescreve a tag oficial `mysql:5.7`

**Evidência:** `docker/docker-compose.yml:23-27`
```yaml
  ruoyi-mysql:
    image: mysql:5.7
    build:
      context: ./mysql
```
Com `image` **e** `build`, o Compose constrói a imagem local e a marca como `mysql:5.7`,
substituindo a tag oficial no cache do Docker da máquina. O mesmo padrão está em
`ruoyi-nacos`, `ruoyi-redis` e `ruoyi-nginx`.

**Efeito:** qualquer outro projeto na mesma máquina que use `mysql:5.7` passa a receber a imagem
customizada do RuoYi, com os `.sql` de seed embutidos.

**Correção sugerida:** usar um nome próprio (`image: qsnvr/mysql:5.7`) ou remover `image` quando
há `build`.

---

## B-007 · BAIXA · `src/main.ts` importa `index.scss` duas vezes

**Evidência:** `ruoyi-qs-nvr-ui/src/main.ts:10` e `:12`
```ts
import '@/assets/styles/index.scss' // global css
import '@/assets/styles/index.scss' // global css
```

**Efeito:** nenhum em runtime (o bundler deduplica), mas indica edição descuidada e infla
marginalmente o tempo de build.

---

## B-008 · BAIXA · Divergência de versão do MySQL entre README e o que roda

**Evidência:** `README.zh-CN.md` exibe o badge `MySQL-8.0`, mas `docker/docker-compose.yml:24`
usa `mysql:5.7` e o cabeçalho dos dumps declara `Source Server Version : 50744`
(`sql/ry-cloud.sql:6`), ou seja MySQL 5.7.44.

**Efeito:** quem monta o ambiente seguindo o README com MySQL 8 pode encontrar incompatibilidade
(`utf8_bin`, `bigint(20)`, `ONLY_FULL_GROUP_BY` por padrão no 8.x).

**Correção sugerida:** alinhar o README ao 5.7 ou migrar os dumps para 8.0. Vale notar que
o MySQL 5.7 está **fora de suporte desde outubro de 2023** — migrar para 8.0 é requisito de
produção, não cosmético.

---

## B-009 · BAIXA · `sys_menu` duplicado: dois botões "Exportar log"

**Evidência:** `sql/ry-cloud.sql`, seed de `sys_menu` — o rótulo `日志导出` aparece duas vezes
(ids 1055 sob "Log de operações" e 1058 sob "Log de acessos"), ambos com a mesma
`perms='monitor:logininfor:export'` na segunda ocorrência.

**Efeito:** cosmético na tela de Menus; após a tradução ficam dois itens "Exportar log" em ramos
diferentes, o que é correto, mas as permissões merecem conferência.

---

## B-010 · BAIXA · Rótulo vazio no export de nível de alarme (introduzido e corrigido aqui)

**Evidência:** `ruoyi-api/ruoyi-api-qs/.../QsDeviceAlarm.java`, `@Excel(readConverterExp = ...)`
do campo `alarmLevel`. O valor original é `"low=低,medium=中,high=高,critical=紧急"`. Como o
glossário mapeia `中` (sozinho, em `登 录 中` = "Entrando") para string vazia, a primeira passada
produziu `medium=`, sem rótulo.

**Status:** **corrigido** durante a execução, via entrada de pré-passe literal em
`i18n/dic-00-prepasse-backend.json`. Registrado aqui porque é exatamente a classe de defeito que
a tradução automática por morfema introduz, e serve de alerta para futuras adições ao dicionário:
**sempre verificar `readConverterExp` e qualquer literal `chave=valor` após mexer no dicionário.**

---

## B-022 · CRÍTICA · Hooks do ZLMediaKit nunca chegavam à aplicação, e o ZLM reiniciava em laço

**Evidência:** `getServerConfig` do ZLM devolvia `hook.enable=1` com **todas** as URLs vazias.
`ZLMMediaServerStatusManager.java:246` monta o prefixo como
`http://{hookIp}:{spring.gateway.prrt}/zlm/index/hook`, e `infra/docker-compose.yml` passava
`--media.hook-ip=zlm` — o nome do próprio módulo, que escuta em 8090. O POST ia para `zlm:8080`
e morria. O caminho correto é o gateway: a rota `/zlm/**` faz `StripPrefix=1` e a whitelist de
`ruoyi-gateway-dev.yml` já libera `/zlm/index/hook/**`.

Somado a isso, `ZLMMediaServerStatusManager.java:227` decide reiniciar o ZLM assim:

    setZLMConfig(mediaServerItem, "0".equals(config.getHookEnable())
            || !Objects.equals(mediaServerItem.getHookAliveInterval(), config.getHookAliveInterval()));

O módulo força `hookAliveInterval=10` e o `config.ini` não definia `alive_interval`, então o ZLM
usava o default 30. `10 != 30` a cada reconexão, e o restart é incondicional depois de gravar a
config ⇒ **laço infinito de reinício** (observado `RestartCount=2` e avisos de `[ZLM-心跳超时]`).

**Efeito:** sem `on_stream_changed` a aplicação nunca sabia que a mídia chegou: `streamPullPlay`
esperava o hook, estourava `AsyncRequestTimeoutException` e deixava o proxy órfão no ZLM — o que
travava aquele dispositivo para sempre com `This stream already exists`. Sem `on_record_mp4`
nenhuma gravação era registrada em `zlm_cloud_record`. Ao vivo, gravação em nuvem e status de
dispositivo estavam todos quebrados pela mesma causa.

**Correção aplicada:** `--media.hook-ip=gateway` no compose, e `infra/zlm/config.ini` convergido
com o que `setZLMConfig` empurra (as 10 URLs de hook implementadas, `alive_interval=10`,
`timeoutSec=30`, `rtp_proxy.port_range`, `continue_push_ms`, `ffmpeg.snap`). Ver D-043. Depois da
correção: `RestartCount=0`, zero pedidos de reinício e `[ZLM HOOK] 流注册` chegando normalmente.

---

## B-023 · CRÍTICA · `rtp_type` invertido no frontend: TCP pedia UDP

**Evidência:** `addStreamProxy` do ZLM lê `rtp_type` como `0=TCP, 1=UDP, 2=multicast`. Os três
pontos de montagem do payload faziam o oposto — `UDP -> 0`, `TCP -> 1` — em
`src/views/qs/dashboard/index.vue` (2×), `src/views/qs/device/index.vue` e
`src/views/qs/live/index.vue`.

**Efeito:** todo dispositivo cadastrado com `protocol=TCP` pedia pull por UDP. Dentro do Docker o
RTP não volta, então o ZLM registrava o proxy e nenhum quadro chegava — `收流超时` no log, timeout
na chamada e proxy órfão. Comprovado nos dois sentidos: `rtp_type=1` nunca entrega quadro;
`rtp_type=0` devolve `code=200` e 400 KB de FLV em 8 s.

**Correção aplicada:** mapeamento invertido nos quatro pontos (commit `a972267`).

---

## B-024 · ALTA · Módulo `ruoyi-job` fora do ar deixa todo dispositivo preso em OFFLINE

**Evidência:** os beans `qsDeviceTask`, `haiKangTask`, `daHuaTask`, `recordPlanTask` e
`cloudRecordTask` vivem em `ruoyi-modules/ruoyi-job` e chamam os outros módulos por Feign. O
módulo não estava no `docker-compose.yml` e os 9 registros de `sys_job` vinham com `status='1'`
(pausado). Fora dos jobs, o detector só roda uma vez, no boot, por `QsCommandLineRunner.java:36`.

**Efeito:** `device_status` ficava OFFLINE, e OFFLINE **bloqueia** `streamPullPlay` e `rtpPlay`.
Consequência prática: nenhuma reprodução funcionava, e o plano de gravação também aborta ao ver
dispositivo offline. O `[流检测失败] TimeoutException` do boot é efeito colateral de máquina
saturada, não a causa — o `orTimeout` é por dispositivo e um future que estoura apenas omite
aquele dispositivo, sem marcá-lo offline.

**Correção aplicada:** serviço `job` adicionado ao compose e jobs 100, 102, 103, 104, 105 e 106
com `status='0'`. Resultado medido: 18 dispositivos RTSP ON pelo detector, 2 Hikvision e 1 Dahua
ON por login de SDK.

---

## B-025 · BAIXA · CJK cru na resposta do módulo `ruoyi-job`

**Evidência:** `PUT /schedule/job/run` com `jobGroup` errado devolve
`{"msg":"任务不存在或已过期！","code":500}`. O módulo `ruoyi-job` ficou fora do escopo da tradução
porque não estava em execução quando o inventário foi levantado.

**Efeito:** mensagens em chinês na tela de tarefas agendadas.

**Status:** pendente. O módulo precisa passar pelo mesmo pipeline B1–B8.

---

## B-026 · CRÍTICA · O plano de gravação nunca gravava, e relatava sucesso

**Evidência:** `MediaServerServiceImpl.play(QsDevice device, Boolean record, ErrorCallback cb)`
recebe `record` e **descarta**, usando no lugar
`streamPullPlay.setEnable_mp4("1".equals(device.getEnableMp4()))`. O
`ZlmRecordPlanServiceImpl` chama `devicePlayService.play(device, true, ...)` e loga
`[录像] 开启成功`. Como os dispositivos são cadastrados com `enableMp4='0'`, o stream subia sem
gravação e o log dizia que deu certo.

**Efeito:** gravação programada silenciosamente inexistente. Nenhum mp4, nenhuma linha em
`zlm_cloud_record`, nada na tela de gravações — com a tarefa reportando sucesso.

**Correção aplicada:** `setEnable_mp4(Boolean.TRUE.equals(record) || "1".equals(device.getEnableMp4()))`.

---

## B-027 · CRÍTICA · `rtp_type` fixo em UDP no backend

**Evidência:** o mesmo `play(...)` fixava `streamPullPlay.setRtp_type("1")`. É o irmão de B-023,
mas no backend e sem nenhuma condição.

**Efeito:** qualquer stream aberto por esse caminho (plano de gravação, pull sob demanda pelo hook
`on_stream_not_found`) pedia UDP e nunca recebia mídia.

**Correção aplicada:** derivado do `protocol` do dispositivo, TCP por padrão.

---

## B-028 · MÉDIA · Tipo de gravação do Dahua voltava em chinês na resposta da API

**Evidência:** `queryRecord` devolvia `"type": "普通录像"`. Vem de
`Res.string().getRecordTypeStr(...)`, que lê um `ResourceBundle` cujo locale está **fixo em
chinês** no construtor (`Res.java:17`, `switchLanguage(LanguageType.Chinese)`). Os valores ficam
escapados como sequências unicode em `res_zh_CN.properties`, e o arquivo usa CR como fim de linha
— por isso não apareceram em nenhuma varredura de CJK do inventário.

**Efeito:** a tela de reprodução no dispositivo mostrava o tipo de gravação em chinês.

**Correção aplicada:** `getRecordTypeStr` é o único método de `Res` que chega ao usuário
(verificado por varredura em `service/` e `controller/`), então os 6 rótulos passaram a ser
devolvidos direto, em termos de CFTV brasileiro (POS → PDV). Duas mensagens do mesmo caminho
tinham ordem de palavras errada vinda da tradução automática:
`"Intervalo não pode excede passou 1 dia"` e `"Buscar não e Gravação"`.

---

## B-029 · ALTA · Escuta de alarme desligada na configuração semeada

**Evidência:** `ruoyi-dahua-dev.yml` e `ruoyi-haikang-dev.yml` no Nacos traziam
`enable-alarm-listen: false`. Sem isso, `NET_DVR_SetupAlarmChan_V41` (Hikvision) e
`CLIENT_StartListenEx` (Dahua) nunca são chamados.

**Efeito:** nenhum evento de dispositivo chegava. A tela de alarmes só mostrava dados de
desenvolvimento do dump original.

**Correção aplicada:** `--haikang.enable-alarm-listen=true` e `--dahua.enable-alarm-listen=true`
no compose. Resultado medido: alarmes reais de `video_loss` do NVR Hikvision gravados em
`qs_device_alarm`, e mudanças de estado do Dahua sendo processadas.

---

## B-030 · ALTA · Alarme repetido inunda a tabela (medido: ~83 mil linhas/dia por gravador)

**Evidência:** condição permanente no dispositivo — perda de sinal num canal IP sem câmera, o
canal 43 do NVR Hikvision, que é o canal IP 11, já que gravadores Hikvision numeram canal IP a
partir do 33 — faz o SDK reemitir o mesmo alarme a cada segundo. Medido com
`SELECT COUNT(*) FROM qs_device_alarm` em janelas de 30 s: **58 alarmes/min**, ~83.520/dia, de um
único gravador. Com vários canais em condição semelhante a ordem de grandeza passa de 1 milhão de
linhas por dia.

**Efeito:** a tabela cresce sem limite e a tela de alarmes fica inútil, mostrando centenas de
repetições do mesmo evento e escondendo qualquer alarme diferente.

**Correção aplicada:** supressão de repetido em `QsDeviceAlarmServiceImpl.insertQsDeviceAlarm`,
que é o ponto único por onde todos os SDKs passam (Feign `/add`). Repetição do mesmo
`(dispositivo, canal, tipo)` dentro da janela é descartada; a **primeira** ocorrência sempre
passa, então nada é escondido. Janela em `qs.alarm.janela-supressao-segundos`, default 60, e `0`
desliga. Medido depois: **1 alarme/min** para a mesma condição permanente.

---

## B-031 · CRÍTICA · Seed inutilizável em instalação nova depois da coluna `rtsp_port`

**Evidência:** `add-rtsp-port.py` acrescentou `rtsp_port` como 6ª coluna do
`CREATE TABLE qs_device` (entre `port` e `user_name`). Os 4 `INSERT` de `qs_device` no seed
são **posicionais** — não listam colunas — então ficaram com um valor a menos. Em banco já
criado nada acontece; em instalação nova:

```
2026-08-10 22:47:44+00:00 [Note] [Entrypoint]: running /docker-entrypoint-initdb.d/01-ry-cloud.sql
ERROR 1136 (21S01) at line 456: Column count doesn't match value count at row 1
```

**Efeito:** o entrypoint do MySQL para no primeiro script que falha, então
`02-ry-config.sql` **não roda** e o banco `ry-config` fica sem as 13 tabelas do Nacos. O
Nacos sobe, não encontra datasource e morre em laço:

```
Caused by: java.lang.IllegalStateException: No DataSource set
```

Como todo módulo depende do Nacos para configuração e descoberta, a stack inteira não sobe.
Foi exatamente assim que a primeira subida na máquina nova falhou — e teria falhado em
qualquer instalação de cliente.

**Correção aplicada:** `i18n/corrigir-seed-rtsp-port.py` insere `554` (o DEFAULT da coluna)
na posição correta das 4 tuplas. Lê a ordem das colunas do próprio `CREATE TABLE` em vez de
confiar num índice fixo, e o divisor de valores acompanha aspas para não confundir vírgula
dentro de texto.

**Verificação:** seed carregado num MySQL 5.7 descartável — nenhum erro, 45 tabelas em
`ry-cloud` e 13 em `ry-config`.

**Lição para o futuro:** ao mexer em `CREATE TABLE` de uma tabela que tenha `INSERT`
posicional no seed, **sempre** recarregar o seed num banco limpo. Banco existente esconde
esse defeito por completo.

---

## B-032 · MÉDIA · Alarme de dispositivo cadastrado depois do módulo de SDK é descartado

**Evidência:** o alarme chega e é jogado fora:

```
[ZLM/SDK] 报警信息 - 设备IP:172.25.253.100, 报警类型:base Alarme V30 (0x4000)
未找到设备信息 - 设备ID:DS-7616NXI-..., 设备IP:172.25.253.100
```

`AlarmDataParse.java:322` resolve o dispositivo em
`HaiKangServiceImpl.getQsDeviceMap().get(deviceIp)` — um `Map` em memória preenchido no
login do SDK. Dispositivo cadastrado **depois** que o módulo subiu não está nesse mapa, e o
alarme é descartado com um `warn`.

**Efeito:** numa instalação nova, o operador cadastra os dispositivos, os alarmes chegam do
gravador, e nenhum aparece na tela — sem erro visível na interface.

**Contorno aplicado:** reiniciar `haikang` e `dahua` depois de cadastrar dispositivos. Feito
na migração; os alarmes passaram a ser gravados na sequência.

**Correção sugerida (não aplicada):** ao não encontrar o IP no mapa, consultar
`RemoteQsDeviceService` antes de descartar, e popular o mapa com o resultado. É mudança de
lógica num caminho de callback nativo, então fica registrada para decisão.

---

## B-033 · ALTA · Validação de coordenada rejeitava todo o Brasil

**Evidência:** em `views/qs/map/index.vue` e `views/qs/dashboard/index.vue`:

```js
if (!data.longitude || data.longitude < 0 || !data.latitude || data.latitude < 0) {
  proxy.$modal.msgError("Sem localização")
  return
}
```

**Efeito:** no Brasil a longitude é **sempre** negativa e a latitude também, fora do extremo
norte. Ponta Grossa-PR é (-25,09; -50,16): as duas coordenadas caem no `< 0` e o dispositivo
era tratado como "sem localização". Ou seja, centralizar o mapa num dispositivo e reproduzir
a partir do mapa nunca funcionariam com coordenada brasileira — só com coordenada do
hemisfério norte e leste, como a da rede do autor original.

**Correção aplicada:** função `temCoordenada()` nos dois arquivos, que exige número finito,
diferente de zero e dentro de [-90,90] / [-180,180], sem presumir sinal.

**Observação de dado:** o dispositivo 41 estava com `longitude=-25.095` e
`latitude=-50.117` — os valores trocados entre as colunas. O fluxo de gravação foi verificado
e persiste corretamente (o que se clica é o que se salva), então a inversão veio de
preenchimento manual anterior. Corrigido para (-50.1633; -25.0945).

---

## B-034 · ALTA · O detector de status não escala para muitos canais no mesmo gravador

**Evidência:** `StreamDetector.detectSingle` abre uma **sessão RTSP completa** com
`FFmpegFrameGrabber` no `live_address` de cada dispositivo, a cada minuto (job
`qsDeviceTask`). Com os 16 canais do NVR Intelbras cadastrados, medido na máquina de
operação (28 núcleos, sem saturação de CPU):

```
ip_address       type  device_status  qtd
172.25.0.28      1     OFFLINE         12
172.25.0.28      1     ON               4
172.25.253.108   1     ON               1     <- camera avulsa, sempre ON
172.25.253.100   7     ON               1     <- entrada SDK do mesmo NVR, sempre ON
```

E no log do módulo `qs`: **109 falhas do detector em 5 minutos**
(`[流检测失败] ... TimeoutException`).

A concentração é a prova: o problema não aparece na câmera avulsa nem nas entradas por SDK,
só nos 16 canais que dividem **um** gravador. O detector disputa sessão RTSP com o próprio
streaming — são 16 sessões extras por minuto, além das que o ZLMediaKit já mantém abertas
para reproduzir e gravar.

**Efeito:** `device_status` fica oscilando, e `OFFLINE` **bloqueia** `streamPullPlay` e
`rtpPlay`. Na prática o operador vê dispositivos que funcionam aparecerem como offline e
recusarem reprodução. O ao vivo em si está comprovado nos 18 canais
(`infra/testar-ao-vivo.sh`, com bytes de vídeo reais) — o que falha é o indicador de status.

**Correção sugerida (não aplicada — muda lógica e precisa de validação própria):** parar de
sondar quem já está publicado. O ZLMediaKit já sabe quais streams existem
(`getMediaList`), então o detector deveria (1) marcar `ON` direto para quem está publicado,
sem abrir sessão nenhuma, (2) sondar só os ociosos, e (3) usar sondagem leve — TCP connect
mais `OPTIONS` do RTSP — em vez de subir um decodificador. Isso reduz de 16 sessões por
minuto para quase zero no caso comum.

**Contorno até então:** manter em `ON` os dispositivos em uso, ou desabilitar o job 103
(`qsDeviceTask`) e deixar o status dos RTSP fixo:

```bash
docker exec qsnvr-mysql mysql -uroot -phaoxin -e \
  "USE \`ry-cloud\`; UPDATE sys_job SET status='1' WHERE job_id=103;"
docker restart qsnvr-job
docker exec qsnvr-mysql mysql -uroot -phaoxin -e \
  "USE \`ry-cloud\`; UPDATE qs_device SET device_status='ON' WHERE type='1' AND status='ENABLE';"
```

Os jobs de SDK (100 e 102) continuam valendo — aqueles verificam login, não abrem stream, e
se mostraram estáveis.

---

## B-035 · MÉDIA · `infra/testar-ao-vivo.sh` disputa com o pull sob demanda (defeito do próprio teste)

**Evidência:** o script apaga os proxies (`delStreamProxy`) antes de chamar `streamPullPlay`,
para medir a subida do zero. Depois que o hook `on_stream_not_found` passou a funcionar
(B-022), o ZLM avisa a aplicação no instante em que alguém pede um stream inexistente e ela
levanta o stream sozinha — então o script e o hook correm pelo mesmo stream. Resultado
observado: `sem URL de saída` para uns (a API responde `This stream already exists`) e
`0 bytes` para outros (a URL veio, mas o stream estava sendo recriado).

**Contra-prova de que o sistema está bom, não o teste:**

```
  stream: device_2086953405821730816
  127.0.0.1:8092/rtsp/....live.flv        200000 bytes (limite do teste)
  172.25.0.67:8092/rtsp/....live.flv      200000 bytes (limite do teste)
  curl -w:                                http 200, 1782568 bytes
```

e o ZLM publicando 13+ streams simultâneos a 1280x720 H264, medido por `getMediaList`.

**Efeito:** nenhum no produto — é a ferramenta de validação que ficou não confiável. Importa
registrar porque uma medição que contradiz a realidade é pior do que não medir: leva a
"consertar" o que não está quebrado.

**Correção sugerida:** parar de apagar o proxy. O teste deve (1) chamar `streamPullPlay`,
(2) aceitar `This stream already exists` como sucesso e obter a URL por
`getStreamInfoByAppAndStream`, e (3) esperar o stream aparecer em `getMediaList` antes de
medir bytes, em vez de baixar imediatamente.

---

## B-036 · ALTA · Sincronizar `infra/` sobrescreve o `.env` e o vídeo passa a apontar para a máquina errada

**Evidência:** depois de sincronizar scripts e documentação para a máquina de operação com
`tar -czf - ... infra | ssh ... tar -x`, o `infra/.env` do remoto foi substituído pelo local:

```
  .env no remoto:  MEDIA_STREAM_IP=172.25.0.38      <- IP da maquina de trabalho
```

No restart seguinte, o módulo `zlm` gravou esse valor em `zlm_media_server.stream_ip`, e a API
passou a devolver ao navegador `http://172.25.0.38:8092/rtsp/....live.flv`.

**Efeito traiçoeiro:** as duas máquinas estão na mesma LAN, então a URL **responde** — o vídeo
aparece, mas vindo do ZLMediaKit da máquina errada. Só falharia quando aquela máquina fosse
desligada, e o sintoma (vídeo que parou sem motivo) não aponta para a causa. Detectado
comparando a URL devolvida pela API com o host onde a stack roda.

**Correção aplicada:** `infra/.env` excluído da transferência em
`infra/migrar-para-remoto.sh`. O arquivo é por máquina; a fase `enviar` já o escreve com o IP
correto do destino.

**Como conferir depois de qualquer deploy:**

```bash
docker exec qsnvr-mysql mysql -uroot -phaoxin -N -e \
  "USE \`ry-cloud\`; SELECT stream_ip FROM zlm_media_server WHERE id='hxkj_zlm';"
```

Tem de bater com o IP da máquina que hospeda a stack.

---

## B-040 · CRÍTICA · Um espectador por dispositivo — RESOLVIDA

**Evidência:** duas estações abrindo o mosaico das mesmas câmeras. Funciona em uma e falha na
outra, alternando. Medido: 25 streams publicados, apenas **1 com espectador**.

O sistema tratava "stream já publicado" como **erro** em vez de devolver a URL do stream que
já está no ar. O ZLMediaKit serve muitos leitores do mesmo stream sem problema — quem
impedia era a camada da aplicação.

**Correção aplicada (commit `1c1a120`):**

1. `MediaServerServiceImpl.rtpPlay` (~1068) — o caminho do SDK **não tinha verificação
   nenhuma** de stream existente, ao contrário do `streamPullPlay`. Agora devolve o
   `StreamInfo` publicado em vez de abrir um segundo servidor RTP para o mesmo canal.
2. `ZLMMediaNodeServerServiceImpl.startProxy` (~150) — `"This stream already exists"` deixou
   de virar exceção; devolve a chave existente.

**Verificado:** correção compilada no jar (extraída e conferida), container rodando o jar
novo, e dupla chamada devolvendo URL na segunda vez em SDK Hikvision e RTSP remoto — onde
antes falhava.

### Segundo mecanismo — a flag `deviceStatus` barrando um stream que está no ar

A correção acima resolvia "stream já publicado", mas o teste dele vinha **depois** de um
portão que rejeitava a requisição antes: `deviceStatus == "OFFLINE"`.

- `MediaServerServiceImpl.streamPullPlay:684-686` lançava `Dispositivo offline`;
  a verificação de stream publicado só vinha em `:688`.
- `MediaServerServiceImpl.rtpPlay:1059-1062` tinha o mesmo portão; a verificação nova
  estava em `:1071`.

Quem escreve essa flag é `QsDeviceServiceImpl.task()` (`:461-492`), que sonda o
`liveAddress` do DVR com ffmpeg e 3 s de timeout em `StreamDetector.detectSingle`
(`:44-72`) e grava `OFFLINE` **em qualquer exceção**. Nos DVRs remotos por DDNS a sonda
falha com frequência — e ainda concorre com a sessão RTSP que o próprio ZLM mantém aberta
contra o mesmo gravador.

**Medição que fecha o caso (11/08, 18:16–18:20):** 7 dos 12 canais RTSP (261-265, 269, 272)
estavam com `deviceStatus=OFFLINE` no banco **enquanto seus streams entregavam 0,3–1,5 MB de
vídeo em 5 s** no ZLM. `POST /zlm/streamPullPlay` nesses 7 devolvia **HTTP 500 "Dispositivo
offline"**; nos outros 5, URL normal. A flag ficou estável nesse estado por 3 min de
amostragem — não é um piscar de um segundo.

É exatamente o sintoma de campo: a flag não afeta quem **já está conectado** (o player segura
o WebSocket), só quem **abre depois**. A estação que abriu o mosaico com o canal marcado `ON`
continua vendo; a que abre enquanto está `OFFLINE` recebe bloco preto. Trocando a ordem de
quem abre primeiro, troca quem fica sem imagem — "funciona numa e falha na outra, alternando".

**Correção:** consultar o stream publicado **antes** do portão, e só aplicar o portão se o
stream não existir. Stream publicado é prova de vida melhor do que a flag: se o ZLM está
entregando mídia, a URL é devolvida; a flag passa a decidir apenas se vale tentar *levantar*
um stream que não existe.

**Verificado (11/08, 18:24–18:27), com o jar novo no ar:**

| Verificação | Resultado |
|---|---|
| Os mesmos 6 canais ainda `OFFLINE` com stream vivo | ✅ 12/12 devolvem URL (antes, 500) |
| Duas estações simultâneas, 25 câmeras | ✅ 25/25 com URL nas duas |
| `readerCount` em cada um dos 25 streams | ✅ **2**, estável de t=60 s a t=140 s |
| Vídeo real chegando nas duas estações | ✅ 25/25, 0 quedas em 130 s |

### As duas pistas anteriores — descartadas com medição

- **Guarda `已经请求中，等待结果` (`:1107`)** — não retorna em silêncio: registra o callback do
  segundo chamador em `:1106` (`inviteStreamService.once`) antes do `return` em `:1108`, e o
  callback é disparado por `inviteStreamService.call` no caminho de erro (`:1236`). Observado
  em campo: 17:20:07 caiu na guarda, 17:22:07 recebeu `code=-2 收流超时`. O defeito real ali é
  outro e **continua aberto**: o segundo chamador herda o prazo do primeiro, que pode chegar a
  180 s (`user-settings.play-timeout` no Nacos).
- **`getStreamInfoByAppAndStreamWithCheck` devolvendo `null` com o stream publicado** — sem
  respaldo. O REST do ZLM respondeu 25 `getMediaList` concorrentes em ≤ 0,35 s, e ficou em
  1 ms mesmo com 25 snapshots ffmpeg simultâneos. Em todas as execuções com duas estações a
  função devolveu o stream publicado corretamente (`reaproveitando` em 100% dos casos).
- **"Uma estação derruba a outra"** — não reproduziu. Duas estações simuladas, entrando e
  saindo em momentos separados, mantiveram `readerCount=2` sem uma única interrupção.

**Achados colaterais, não corrigidos aqui:**

1. `ZlmController.rtpPlay:246-254` (e `rtpPlayback:323-331`): no timeout do `DeferredResult`
   chama `stopRtpPlay`, que fecha o servidor RTP e manda `stopPlay` no SDK — **derrubando o
   canal para todos os espectadores** por causa do timeout de *um* deles. Não disparou nos
   testes, mas é um caminho de destruição global acionado por um cliente só.
2. `stopStreamPullPlay` devolve 500 `Nó de proxy não encontrado` nos 12 canais RTSP: o
   registro do dispositivo fica com `streamKey`/`mediaServerId` vazios mesmo com o stream no
   ar. O botão de fechar bloco da UI falha do mesmo jeito.
3. Sobre `http://172.25.0.67` o nginx serve **HTTP/1.1** (só o 443 tem `http2 on`). As 50
   chamadas XHR do mosaico de 25 (um `GET /qs/device/{id}` + um POST de play por bloco)
   passam por 6 conexões. Uma chamada de play que demore 180 s ocupa 1 das 6.

**Contexto de diagnóstico:** `PROBLEMA-MULTIPLOS-ESPECTADORES.md` (armadilhas já pagas
seguem valendo).
