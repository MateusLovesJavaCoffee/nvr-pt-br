# Problema aberto: múltiplos espectadores no mesmo dispositivo

Dossiê para resolver em contexto limpo. Contém o que já foi verificado (não repetir), o que é
hipótese (marcado), e o plano de diagnóstico. Caminhos relativos a `analise-migracao-vms/`.

---

## 1. Sintoma, nas palavras do usuário

> "quando funciona nesse notebook não funciona no outro computador e quando funciona no outro
> computador não funciona nesse notebook"

Duas estações abrindo o mosaico das **mesmas** 25 câmeras (grupo `TESTE MOSAICO 25`). A
imagem funciona em uma e falha na outra, alternando. É exclusividade de um espectador por
dispositivo.

Contexto operacional: 25 câmeras, sendo 13 por SDK local (8 Hikvision + 5 Intelbras) e 12 por
RTSP em DVRs remotos via DDNS.

---

## 2. O que JÁ foi corrigido e verificado — não refazer

Commit `1c1a120` em `ruoyi-qs-nvr` (branch `feature/i18n-pt-br`):

**Correção A** — `MediaServerServiceImpl.rtpPlay`, linha ~1068:
antes de chamar `play()`, consulta `getStreamInfoByAppAndStreamWithCheck(app, streamId,
mediaServer.getId(), null, false)`; se não for nulo, devolve o `StreamInfo` existente pelo
callback com sucesso. Antes **não havia verificação nenhuma** nesse caminho.

**Correção B** — `ZLMMediaNodeServerServiceImpl.startProxy`, linha ~150:
`addStreamProxy` devolvendo `"This stream already exists"` deixou de virar exceção; agora
devolve a chave `__defaultVhost__/<app>/<stream>`.

**Verificações feitas:**

| Verificação | Resultado |
|---|---|
| Correção compilada no jar | ✅ confirmado extraindo `.class` do jar com `zipfile` |
| Container rodando o jar novo | ✅ jar `17:18`, container iniciado `17:18` |
| Dupla chamada, SDK Hikvision | ✅ 2ª chamada devolve URL (antes falhava) |
| Dupla chamada, RTSP remoto | ✅ 2ª chamada devolve URL (antes falhava) |
| Mosaico chama `stopRtpPlay`/`closeStreams`? | ❌ **não chama** — frontend descartado como causa |

Ou seja: a correção está no ar e funciona no caso simples. **O sintoma persiste**, então há
outro mecanismo.

---

## 3. Duas pistas fortes encontradas depois da correção

### Pista 1 — guarda de "requisição em andamento" que pode não chamar o callback

`MediaServerServiceImpl.java:1107`:

```java
log.info("[点播开始] 已经请求中，等待结果， deviceId: {}, channel: {}", device.getId(), device.getId());
```

Traduzindo: *"já em requisição, aguardando resultado"*. Existe um mecanismo de deduplicação
dentro do `play()` privado (linha 1097). **`[HIPÓTESE]`** Se esse caminho retorna sem invocar
o `ErrorCallback`, a requisição HTTP do segundo cliente fica pendurada até o timeout — e o
player nunca recebe URL.

Isso casaria com um sintoma observado e **ainda não explicado**: chamadas de `rtpPlay` que
voltam **vazias** (sem JSON), não com erro. Aconteceu com o Intelbras local e com os DVRs
remotos.

**Primeira coisa a ler:** `MediaServerServiceImpl.java:1097-1130`, especialmente o que
acontece no caminho da linha 1107 — se há `return` sem `callback.run(...)`.

### Pista 2 — a verificação da Correção A pode falhar e cair no caminho antigo

`getStreamInfoByAppAndStreamWithCheck` está em `MediaServerServiceImpl.java:788`.
**`[HIPÓTESE]`** Se ela devolver `null` mesmo com o stream publicado — por divergência de
`mediaServerId`, por consultar um schema específico, ou por corrida durante as 25 chamadas
simultâneas —, o código segue para `play()` e **abre um novo servidor RTP para o mesmo
canal**. O SDK empurra para um destino só, então o espectador anterior perde a imagem.

No teste de dupla chamada isso não apareceu porque o stream tinha acabado de ser criado. Com
25 blocos e duas estações, a janela é diferente.

---

## 4. Diagnóstico — sequência exata

```bash
# 1. estado limpo
ssh iris@172.25.0.67 'curl -s -G "http://127.0.0.1:8092/index/api/close_streams" \
  --data-urlencode "secret=hxkj_zlm" --data-urlencode "force=1"'
```

2. Abrir o mosaico na **máquina A** (`http://172.25.0.67` → Mosaico → Restaurar layout).
   Confirmar imagem.
3. Abrir o mosaico na **máquina B**.
4. Ler o log:

```bash
ssh iris@172.25.0.67 'docker logs --since 5m qsnvr-zlm-svc 2>&1 \
  | grep -aE "点播开始|reaproveitando|已经请求中" | tail -40'
```

Interpretação:

| O que aparece | Significa |
|---|---|
| `reaproveitando` para os streams da máquina B | Correção agindo. O problema é em outro lugar |
| `点播开始 ... 流ID：X` **duas vezes** para o mesmo X | Pista 2 confirmada: verificação falhou, abriu 2º servidor RTP |
| `已经请求中，等待结果` | Pista 1 confirmada: caiu na guarda de dedupe |

5. Em paralelo, conferir se o ZLM tem múltiplos leitores por stream (prova de que dois
   navegadores estão realmente consumindo):

```bash
ssh iris@172.25.0.67 'curl -s "http://127.0.0.1:8092/index/api/getMediaList?secret=hxkj_zlm" \
 | python3 -c "
import sys,json,collections
d=json.load(sys.stdin); v={}
for m in d.get(\"data\") or []:
    k=m.get(\"stream\"); v[k]=max(v.get(k,0), m.get(\"readerCount\") or 0)
print(\"leitores por stream:\", dict(collections.Counter(v.values())))"'
```

Com duas estações assistindo, o esperado é **2 leitores** em cada stream. Se der 1, uma das
estações não conectou.

---

## 5. Correção candidata

Se a Pista 2 se confirmar, a verificação precisa ser **robusta**, consultando o ZLM
diretamente em vez de depender do `StreamInfo` reconstruído:

```java
// em rtpPlay, antes de play(): pergunta ao ZLM se o stream existe, sem intermediario
ZLMResult<List<MediaInfo>> r = zlmresTfulUtils.getMediaList(mediaServer,
        rtpServerParam.getApp(), rtpServerParam.getStreamId());
boolean publicado = r != null && r.getData() != null && !r.getData().isEmpty();
```

Se a Pista 1 se confirmar, a guarda da linha 1107 precisa **registrar o callback do segundo
chamador** na assinatura de hook existente (`HookSubscribe` / `subscribe.addSubscribe`), para
que ele receba o `StreamInfo` quando a mídia chegar — em vez de retornar em silêncio.

Vale checar se `streamPullPlay` (linha 666) tem a mesma guarda e o mesmo defeito.

---

## 6. Como compilar e implantar

```bash
# local (Windows), build
cd "C:\Users\mateus.ulrich\Documents\nvr stream\ruoyi-qs-nvr"
export JAVA_HOME="C:\Program Files\Microsoft\jdk-17.0.20.8-hotspot"
export PATH="/c/tools/apache-maven-3.9.9/bin:$PATH"
mvn -o -q -pl ruoyi-modules/ruoyi-zlm -am -DskipTests package

# enviar e recompilar no servidor
tar -czf - ruoyi-qs-nvr/ruoyi-modules/ruoyi-zlm/src | ssh iris@172.25.0.67 'tar -C ~/nvr-stream -xzf -'
ssh iris@172.25.0.67 'export JAVA_HOME=$HOME/opt/jdk17; export PATH="$JAVA_HOME/bin:$HOME/opt/maven/bin:$PATH"; \
  cd ~/nvr-stream/ruoyi-qs-nvr && mvn -o -q -pl ruoyi-modules/ruoyi-zlm -am -DskipTests package && \
  cd ~/nvr-stream && docker compose -f infra/docker-compose.yml up -d --force-recreate zlm'
```

**Use `--force-recreate`, não `restart`:** o jar é substituído no disco e um `restart` pode
carregar o arquivo pela metade (aparece como `ClassNotFoundException` de classe do logback).

**Nunca sincronize `infra/.env` para o servidor** — ele carrega o `MEDIA_STREAM_IP`, que é
diferente em cada máquina. Sobrescrever faz o sistema entregar ao navegador URLs de vídeo
apontando para a máquina errada (B-036).

Conferir que a correção entrou no jar:

```bash
ssh iris@172.25.0.67 'cd ~/nvr-stream/ruoyi-qs-nvr/ruoyi-modules/ruoyi-zlm/target && python3 -c "
import zipfile
b = zipfile.ZipFile(\"ruoyi-modules-zlm.jar\").read(\"BOOT-INF/classes/com/ruoyi/zlm/service/impl/MediaServerServiceImpl.class\")
print(\"presente\" if b\"reaproveitando\" in b else \"AUSENTE\")"'
```

---

## 7. Protocolo de teste de aceitação

O bug só se manifesta com **duas estações**. Teste de uma máquina só não vale.

1. `close_streams` no servidor
2. Máquina A: mosaico → Restaurar layout → confirmar imagem nos 25 blocos
3. Máquina B: mosaico → Restaurar layout → confirmar imagem nos 25 blocos
4. **Voltar à máquina A e confirmar que ela continua com imagem** ← o passo que hoje falha
5. `readerCount` = 2 em cada stream

---

## 8. Ambiente

- **Servidor:** `iris@172.25.0.67`, acesso por chave SSH já configurado. 28 núcleos, 31 GB.
  Projeto em `~/nvr-stream`. `sudo` exige senha — indisponível.
- **App:** http://172.25.0.67 (`admin` / `admin123`). HTTPS também disponível
  (certificado autoassinado, aceitar uma vez)
- **Estação de teste:** notebook i5-1035G1, 4 núcleos, WiFi 5 GHz
- Layout de 25 salvo em `localStorage`, chave `live-layout-config`, **origem
  `http://172.25.0.67`** (localStorage é por origem — em HTTPS não estará lá)

---

## 9. Armadilhas de diagnóstico já pagas — não cair de novo

1. **`infra/testar-ao-vivo.sh` dá falso negativo.** Ele apaga o proxy antes de chamar a API e
   corre com o hook `on_stream_not_found`, que recria o stream no mesmo instante. Resultado:
   `sem URL` ou `0 bytes` para streams que estão perfeitamente saudáveis (B-035).
2. **`infra/preparar-teste-mosaico.sh` pré-sobe os streams**, o que *provoca* o caminho
   "já existe". Para testar o mosaico limpo, garanta que **nada** esteja publicado antes.
3. **Canal vazio responde HTTP 200** com o `logo.png` do ZLM (**47255 bytes**). Conferir
   tamanho, não código HTTP.
4. **O log mente sobre o canal.** `MediaServerServiceImpl.java:1271` imprime
   `通道编号` (número do canal) passando `device.getId()` — os dois argumentos são o id. Não dá
   para inferir o canal usado a partir do log. É defeito só de log, mas engana.
5. **Streams remotos por SDK não funcionam** (login sim, mídia não —
   `[创建RTP服务器] 失败, code: -2, 收流超时`). Se um bloco remoto estiver preto, confirme se
   ele é RTSP antes de investigar.

---

## 10. Estado registrado

`docs/BUGS-ENCONTRADOS.md`, **B-040**, marcado como **correção parcial** — não ler como
resolvido. Este dossiê é a continuação dele.
