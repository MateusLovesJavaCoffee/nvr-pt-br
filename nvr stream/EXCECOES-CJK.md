# EXCEÇÕES CJK — o que permanece em chinês e por quê

Critério de aceite: `LC_ALL=C.UTF-8 grep -rP '[\x{4e00}-\x{9fff}]' src/` no frontend retorna
**zero** em código de UI. Este arquivo lista tudo o que ficou fora, com justificativa e o que
seria necessário para resolver.

> **Nota de ambiente:** no Git Bash do Windows, `grep -P` falha com
> `-P supports only unibyte and UTF-8 locales`. Prefixe `LC_ALL=C.UTF-8` em toda verificação.

## Estado da verificação

| Escopo | Comando | Resultado |
|---|---|---|
| Frontend, código | `grep -rlP '[\x{4e00}-\x{9fff}]' src/ \| grep -vE '\.(png\|jpg\|gif\|woff2\|ico)$'` | **0 arquivos** |
| Frontend, tudo em `src/` | `grep -rlP '[\x{4e00}-\x{9fff}]' src/` | 9 arquivos (todos binários — E-01) |
| `sql/ry-cloud.sql` | `grep -cP '[\x{4e00}-\x{9fff}]'` | **0** |
| `sql/ry-config.sql` | `grep -cP '[\x{4e00}-\x{9fff}]'` | **0** |
| `sql/ry_seata_20210128.sql` | `grep -cP '[\x{4e00}-\x{9fff}]'` | **0** (já era) |
| Backend, mensagens de UI (B1–B4) | `traduzir-backend.py` | **0 remanescentes** em 1.115 linhas / 101 arquivos |

---

## E-01 — Assets binários com texto chinês embutido (9 arquivos)

```
src/assets/401_images/401.gif
src/assets/404_images/404.png
src/assets/404_images/404_cloud.png
src/assets/css/iconfont.woff2
src/assets/images/login-background.jpg
src/assets/images/pay.png
src/assets/images/profile.jpg
src/assets/images/zlm-logo.png
src/assets/logo/logo.png
```

**Por quê ficou:** são imagens e uma fonte de ícones. O grep casa bytes que por coincidência
formam sequências CJK válidas em UTF-8 (metadados, tabelas de glifos) ou o texto está
rasterizado dentro da imagem. Não há string editável.

**Impacto real na tela:**
- `401.gif`, `404.png`, `404_cloud.png` — ilustrações das páginas de erro. Verificar
  visualmente se há texto chinês desenhado (as páginas 401/404 já têm o texto em PT-BR no HTML).
- `login-background.jpg` — fundo da tela de login; se tiver texto chinês, aparece no login.
- `logo.png` — logo na sidebar e no login. **É o item mais visível.**
- `pay.png` — imagem de doação/pagamento do autor original; provavelmente não deveria existir
  em um produto comercial.
- `profile.jpg` — avatar padrão.
- `zlm-logo.png` — logo do ZLMediaKit.
- `iconfont.woff2` — fonte de ícones (iconfont.cn, project id 1291092). O CJK está nos nomes
  internos dos glifos, invisível.

**O que resolve:** substituir os arquivos por versões da marca brasileira. É trabalho de design,
não de tradução. `logo.png` e `login-background.jpg` são pré-requisito de produção.

---

## E-02 — Bundle do EasyPlayer (5 arquivos, 10,2 MB)

```
public/EasyPlayer/EasyPlayer-pro.js      3.684.771 bytes (minificado, sem sourcemap)
public/EasyPlayer/EasyPlayer-pro.wasm    2.603.116 bytes (WebAssembly)
public/EasyPlayer/EasyPlayer-snap.wasm   3.034.592 bytes (WebAssembly)
public/EasyPlayer/EasyPlayer-lib.js        434.948 bytes
public/EasyPlayer/EasyPlayer-decode.js     434.959 bytes
```

Carregado globalmente em `index.html:12`. Não há código-fonte no repositório nem pacote npm
correspondente no `package.json`.

**Por quê ficou:** é um binário de terceiro (TSINGSEE / tsingsee.com). Editar strings dentro de
um bundle minificado de 3,6 MB e de dois `.wasm` é inviável e quebraria a assinatura do produto.

**Opções avaliadas:**

| Opção | Custo | Risco | Recomendação |
|---|---|---|---|
| (a) Aceitar como está | zero | textos internos do player (tooltip, erro de stream) podem aparecer em chinês | **Aceitar por ora** — a UI ao redor do player está 100% em PT-BR e as mensagens de erro de stream que o produto exibe vêm do Vue (`views/components/common/...`), não do player |
| (b) Override por CSS | baixo | só esconde, não traduz; frágil a cada atualização do bundle | descartada |
| (c) Trocar o player | alto | reescrever `views/components/common` + mosaico + timeline | **necessária para produção** — ver risco de licença abaixo |

**`[LACUNA]` L-02:** não foi possível determinar **quais** strings o EasyPlayer exibe sem
provocar erros reais de stream. A validação da Fase 5 não teve dispositivo real. Fica pendente:
abrir a tela ao vivo com um RTSP inválido de propósito e fotografar a mensagem do player.

**Risco de licença (não é só i18n):** o `README.zh-CN.md` avisa explicitamente que o projeto
embute código de terceiros que deve ser substituído ou removido para uso comercial. EasyPlayer é
produto comercial da TSINGSEE — não há licença no repositório autorizando redistribuição.
Detalhado no `RELATORIO-TRADUCAO.md`.

---

## E-03 — Comentários e logs do backend Java (fora do escopo por decisão)

| Categoria | Volume | Motivo |
|---|---|---|
| `log.info/warn/error(...)` | 2.708 linhas em 174 arquivos | vão para o console do servidor, nunca para a UI |
| Anotações Swagger (`@Tag`, `@Operation`, `@Schema`) | 255 linhas em 16 arquivos | visíveis só no Swagger UI, que é ferramenta de desenvolvedor |
| Comentários `//` e `/** */` | ~12.000 literais | não chegam à UI |
| Bindings JNA dos SDKs Hikvision/Dahua | ~9.000 literais só em `ruoyi-modules/ruoyi-dahua` | nomes de campo de `struct` nativa; editar quebra o mapeamento com a `.dll` do fabricante |
| Comentários XML de MyBatis | 30 linhas em 10 mappers | 100% `<!-- 开始时间检索 -->` / `<!-- 结束时间检索 -->` |

Registrado no `DECISION-LOG.md` (D-004).

---

## E-04 — Serviço de mapa chinês (não é CJK, mas é dependência chinesa)

`index.html:14` carrega o Tianditu (天地图), serviço de mapas do governo chinês:

```html
<script src="http://api.tianditu.gov.cn/api?v=4.0&tk=45bcf1e117a1e74f6b0815dc881ced18"></script>
```

Não foi trocado nesta missão (seria mudança de lógica em `views/qs/map/index.vue`).
Bloqueio de produção — ver `DECISION-LOG.md` D-010 e o relatório final.

---

## E-05 — Qualidade dos comentários traduzidos por composição

2.091 dos 4.980 runs CJK do frontend não tinham entrada exata no dicionário e foram traduzidos
por **composição gulosa** (segmentação em sub-termos conhecidos, juntados com espaço). Todos são
comentário de código — nenhuma string visível ao usuário passou por esse caminho: as 2.317
strings visíveis têm entrada curada à mão nos lotes `dic-01` a `dic-04`.

Resultado típico de composição, em `src/settings.ts`:

```ts
/**
 * Menu modo de navegação 1、 puro esquerda lateral 2、 misto combina （ esquerda lateral+topo ） 3、 puro topo
 */
navType: 1,
```

É legível mas não é português natural. **Não é defeito de produto** — é comentário. Corrigir
exige revisão humana comentário por comentário; o dicionário
(`i18n/dicionario-*.json`) é o ponto de entrada para melhorar em lote quando/se houver interesse.

---

## Como reverificar

```bash
cd "ruoyi-qs-nvr-ui" && LC_ALL=C.UTF-8 grep -rlP '[\x{4e00}-\x{9fff}]' src/ | grep -vE '\.(png|jpg|jpeg|gif|woff2|woff|ttf|ico)$'
```

Saída esperada: vazia. Qualquer arquivo listado é uma regressão.
