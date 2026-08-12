# Teste de mosaico com 25 câmeras — medições e gargalos

Ambiente: servidor **172.25.0.67** (Xeon/Core 28 núcleos, 31 GB) servindo; estação de
operação = notebook **i5-1035G1** (4 núcleos / 8 threads, 1,0 GHz base), 15,7 GB, Intel UHD
Ice Lake + NVIDIA MX130, em WiFi 5 GHz.

## Como reproduzir

1. Abra **http://172.25.0.67** (`admin` / `admin123`)
2. Vá em **Mosaico**
3. Clique em **Restaurar layout**

O layout de 25 blocos está salvo no navegador (`localStorage`, chave `live-layout-config`,
origem `http://172.25.0.67`). Se abrir por HTTPS, o layout não estará lá — `localStorage` é
por origem.

Para recriar do zero, na máquina servidora:

```bash
cd ~/nvr-stream
bash infra/preparar-teste-mosaico.sh
```

O grupo **TESTE MOSAICO 25** contém exatamente as 25 câmeras usadas.

## Composição das 25 câmeras

Não é possível tirar 25 de um único gravador — cada equipamento tem teto próprio de sessões.
A composição foi escolhida **por medição**, pegando um pouco de cada:

| Origem | Via | Câmeras | Por que essa via |
|---|---|---|---|
| NVR Hikvision (local) | SDK | 8 | SDK entrega mais que RTSP e dá PTZ |
| NVR Intelbras (local) | SDK | 5 | idem |
| DVR 10229 (DDNS) | RTSP | 3 | SDK não atravessa NAT |
| DVR 1E333 (DDNS) | RTSP | 3 | idem |
| DVR 113C8 (DDNS) | RTSP | 3 | idem |
| DVR 1D263 (DDNS) | RTSP | 3 | idem |
| **Total** | | **25** | |

## Tetos medidos por equipamento

O número que importa não é quantos canais o gravador **tem**, é quantos ele **entrega ao
mesmo tempo**:

| Equipamento | Canais com câmera | Simultâneos entregues |
|---|---|---|
| NVR Hikvision | 9 (de 16 posições) | **9 por SDK** |
| NVR Intelbras local | 16 | **~6 RTSP / ~8 SDK** |
| DVRs remotos (cada) | 16 | **RTSP sim / SDK não** |

Dois achados que economizam tempo de quem for repetir isso:

1. **Canal vazio responde HTTP 200.** O gravador devolve o `logo.png` do ZLMediaKit (exatos
   **47255 bytes**) em vez de um quadro. Conferir tamanho, não código HTTP. Foi assim que
   descobri que o NVR Hikvision tem 9 canais com câmera, não 16.
2. **Numeração de canal do Hikvision começa em 33** para canal IP (33 = câmera 1).

## Onde NÃO está o gargalo

Três suspeitos descartados com medição:

| Camada | Medido | Veredito |
|---|---|---|
| Fonte → servidor | 25 streams, fps de **15 a 31** (média 21,4) | fonte entrega bem |
| WiFi do notebook | 5 GHz, **433 Mbps**, sinal **100%** | folga enorme |
| Banda necessária | 0,5 a 2,3 Mbps por stream → **~30 Mbps** no total | folga enorme |
| Servidor | **load 1,24 em 28 núcleos**, 14,8 GB de 31 GB | praticamente ocioso |
| Limite de 6 conexões HTTP/1.1 | o player usa `ws_flv` (WebSocket), fora desse limite | não se aplica |

O último era **minha hipótese e estava errada** — verifiquei no código antes de tratar como
causa.

## Onde ESTÁ o gargalo

**O navegador.** 25 pipelines WebSocket + 25 decodificadores num i5 de 4 núcleos. Com um
agravante que eu confirmei medindo:

**WebCodecs não existe em HTTP.** Medido na página: `isSecureContext: false`, e
`VideoDecoder is not defined`. A API de decodificação por hardware mais eficiente só é
exposta em contexto seguro. Em `http://` o player fica restrito ao MSE — ou pior, ao
decodificador WASM em software.

Capacidade real de decodificação **deste notebook** (medida com `mediaCapabilities`):

| Codec | Suportado | Fluido | Hardware |
|---|---|---|---|
| H264 720p | sim | sim | **sim** |
| H265 720p | sim | sim | **sim** |
| H265 480p | sim | sim | **sim** |

Ou seja: o hardware dá conta, inclusive de H265. O que faltava era o caminho.

## O que já foi corrigido

1. **`MSE: true` e `WCS: true`** no EasyPlayer. Estavam **ambos em `false`**, o que forçava o
   decodificador WASM em software — consumo de CPU crescendo linearmente por bloco. Era o
   teto que aparecia ao adicionar câmeras.
2. **HTTPS com HTTP/2** no nginx, com certificado de SAN por IP. Libera o WebCodecs e
   multiplexa as conexões.
3. **Mídia na mesma origem** por HTTPS. Sem isso, página em HTTPS buscando vídeo em
   `http://host:8092` é conteúdo misto e o Chrome bloqueia — tela preta.
4. **37 proxies órfãos removidos.** Continuavam puxando vídeo dos gravadores sem dispositivo
   correspondente, consumindo sessões que faltavam para os streams reais.

## O que ainda pode melhorar

1. **Acessar por HTTPS** (`https://172.25.0.67`, aceitar o certificado uma vez). É a mudança
   de maior impacto que está pronta e não foi exercitada: libera WebCodecs e HTTP/2.
2. **Substream no mosaico** (704x480 em vez de 1280x720). É o que os VMS comerciais fazem:
   ~3× menos pixels para decodificar por bloco. Os DVRs Intelbras têm substream confirmado.
3. **Bitrate dos DVRs `d263`**: entregam ~**0,5 Mbps** em 720p. Não engasga, mas fica
   visivelmente ruim. É configuração do gravador, não do sistema.
4. **Encerrar stream sem espectador.** O servidor chegou a manter 49 streams com 25 em uso.

## Limitações honestas deste relatório

- **Não medi dentro do mosaico rodando.** Todas as medições são do servidor, da rede e da
  capacidade do navegador. Falta o que só se vê com os 25 blocos abertos: `readyState` e
  `webkitDroppedFrameCount` por bloco, e qual caminho de decodificação está ativo. As
  tentativas de automatizar isso falharam nesta sessão (a aba saía do mosaico e a extensão
  perdia o alvo).
- **O ganho do `MSE: true` não foi quantificado.** A mudança está no ar, mas não há medição
  antes/depois.
- Os DVRs remotos passam pela internet: latência e banda variam ao longo do dia, então o
  resultado pode diferir entre execuções.

## Por que os dispositivos da planilha não funcionam por SDK

O login SDK funciona em 5 dos 6 (só o `1D263` recusa). O **streaming** não funciona em nenhum:

```
[创建RTP服务器] 失败, code: -2, msg: 收流超时
[ZLM HOOK] rtpServer收流超时: hxkj_zlm->device_...->dahua(0)
```

O módulo abre um servidor RTP local e espera o SDK entregar quadros; isso nunca acontece
atravessando NAT/DDNS. É por isso que os remotos entram por RTSP, que usa uma porta só e
atravessa. Não é ajustável do nosso lado — dependeria de configuração de rede nos DVRs.
