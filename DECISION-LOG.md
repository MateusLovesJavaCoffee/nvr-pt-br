# DECISION LOG — i18n PT-BR do ruoyi-qs-nvr

Registro de toda decisão não-óbvia. Formato: **ID · decisão · alternativas descartadas ·
justificativa**.

---

## D-001 — Estratégia: substituição direta (Opção A), não vue-i18n (Opção B)

**Decisão:** substituir as strings chinesas por PT-BR diretamente no código, SQL e Java. Não
introduzir `vue-i18n` nem `MessageSource`.

**Alternativas descartadas:** Opção B (extração para `pt-BR.js` + chaves).

**Justificativa (medida, não suposta):**

1. **Não existe base de i18n para reaproveitar.** Confirmado: zero ocorrências de `vue-i18n`,
   `useI18n` ou `$t(` no frontend; zero `messages*.properties` no backend
   (`INVENTARIO-STRINGS.md` §3, item "REFUTADA"). A Opção B não é "adotar o mecanismo existente",
   é **construir dois mecanismos do zero**.
2. **A superfície de risco da Opção B é grande e concentrada.** 10.833 ocorrências viram 10.833
   chamadas `$t('chave')`. `src/views/qs/device/index.vue` sozinho tem 3.468 delas em um arquivo
   de 15.980 linhas — cada uma é uma chance de quebrar um binding, um `:placeholder`, um
   `v-if` que compara string, ou uma chave de `readConverterExp`.
3. **A cauda longa mata a economia da Opção B.** 4.994 strings únicas para 10.833 ocorrências =
   fator de reuso de apenas 2,2. As top 100 cobrem 23% das ocorrências; para chegar a 82% são
   necessárias 3.000 chaves. Um arquivo de locale com ~5.000 chaves geradas automaticamente é
   ingerível na prática, e chaves nomeadas à mão custariam mais que a tradução em si.
4. **O banco obriga a Opção A de qualquer forma.** `sys_menu`, `sys_dict_data` etc. não têm
   camada de i18n no RuoYi — o texto é dado. Já que metade da superfície visível é
   necessariamente monolíngue, a Opção B entregaria um sistema "multi-idioma" que, ao trocar o
   idioma, mudaria os botões e manteria o menu inteiro em português. Benefício ilusório.
5. **O destino é produção comercial no Brasil, mono-idioma.** O requisito real é "100% em PT-BR
   e estável", não "pronto para N idiomas".

**Custo aceito:** adicionar um segundo idioma no futuro exigirá a extração que estamos evitando
agora. Mitigação: o dicionário de tradução completo (`i18n/dicionario-cjk-ptbr.json`, ~5.000
pares) fica versionado no repositório — ele é exatamente a matéria-prima de um `zh-CN.js` +
`pt-BR.js` caso a extração seja feita depois, e permite reconstruir o mapeamento original.

---

## D-002 — Nome do produto: "QS NVR"

**Decisão:** `VITE_APP_TITLE` = `QS NVR`; título de carregamento e sidebar idem;
`package.json.description` = `Sistema de monitoramento por vídeo QS NVR`.

**Alternativas descartadas:** (a) manter `ruoyi-qs-nvr` — nome de repositório, não de produto,
e expõe a origem do fork ao usuário final; (b) traduzir 泉视 ("Quanshi") para algo em português —
inventar marca não é decisão de engenharia; (c) nome genérico "Central de Monitoramento" — perde
identificação do produto.

**Justificativa:** "QS" preserva a sigla já presente em todo o código (`qs_*`, `ruoyi-qs`,
`/views/qs/`), some com a referência ao framework RuoYi na cara do usuário, e é neutro o
suficiente para ser trocado por uma marca comercial em um único arquivo (`.env.*`). O nome real
do produto é decisão de negócio — deixei o ponto de troca isolado em 3 arquivos `.env`.

---

## D-003 — Locale: Element Plus `pt-br` + `moment` `pt-br`

**Decisão:** trocar `element-plus/es/locale/lang/zh-cn` por `pt-br` em `src/main.ts:8` e
registrar `moment.locale('pt-br')` no bootstrap.

**Alternativas descartadas:** localizar componente por componente com `el-config-provider`.

**Justificativa:** o locale global resolve de graça paginação, `DatePicker`, `ElMessageBox`,
`el-table` vazio, `el-select` sem match e mensagens de validação do `el-form`.
`moment` é usado direto pelo projeto (`package.json:35`) e tem locale próprio, independente do
dayjs interno do Element Plus — por isso os **dois** precisam ser configurados. Element Plus
2.13.1 tem `lang/pt-br` (verificado em `node_modules/element-plus/es/locale/lang/pt-br.mjs`).

---

## D-004 — Escopo dos comentários: traduzir tudo no frontend, nada no backend

**Decisão:** no frontend, traduzir **todo** CJK, incluindo comentários e JSDoc. No backend,
traduzir apenas os 4 grupos que chegam à UI (B1–B4 do inventário) e deixar comentários,
`log.*` e bindings de SDK intactos.

**Alternativas descartadas:** (a) não traduzir comentário nenhum — deixaria 1.896 ocorrências
em `types/` e `api/` e o critério de aceite "`grep` CJK = zero em `src/`" seria impossível;
(b) traduzir também os comentários do backend — 16.343 literais, dos quais ~9.000 são estruturas
de SDK Dahua, com risco real de quebrar binding JNA por edição acidental.

**Justificativa:** o critério de aceite acordado é grep zero em `src/` do frontend, o que força
os comentários. Além disso `types/` e `api/` são o contrato que um time brasileiro vai ler
diariamente. No backend não há critério de grep zero e o custo/risco inverte-se.

---

## D-005 — `COMMENT` de DDL do SQL: traduzir

**Decisão:** traduzir os 630 `COMMENT '...'` de `CREATE TABLE` em `ry-cloud.sql`.

**Alternativas descartadas:** deixar em chinês (não chegam à UI do produto).

**Justificativa:** dois motivos concretos. (1) O módulo `ruoyi-gen` (gerador de código) lê
`information_schema` e usa o `COMMENT` da coluna como **label do campo** no formulário gerado —
ou seja, comentário de DDL *vira* texto de UI para qualquer tela nova gerada. (2) É o dicionário
de dados que a equipe brasileira vai consultar. Custo marginal: são substituições no mesmo
arquivo que já será reescrito.

---

## D-006 — Padronizações de terminologia ambígua

**Decisão:** 告警/报警 → **Alarme** (nunca "Evento"); 巡航 → **Tour**; 行政区划 → **Região**;
云台 → **PTZ**; 分屏 → **Mosaico**; 预览 → **Ao vivo**; 回放 → **Reprodução**.

**Alternativas descartadas:** 告警 → "Evento" (mais moderno em VMS de nuvem, mas o sistema tem
uma tabela `qs_device_alarm`, um menu "告警管理" e tipos como 移动侦测 — "Alarme" mantém coerência
com o modelo de dados e com Intelbras/Hikvision BR); 行政区划 → "Divisão administrativa"
(burocrático e longo — estoura a árvore lateral).

**Justificativa:** ver `GLOSSARIO-PTBR.md`. Cada par tem uma escolha única e global para evitar
que a mesma coisa apareça com dois nomes em telas diferentes.

---

## D-007 — 抓图/截图 → "Snapshot" em controles, "captura" em texto corrido

**Decisão:** botão/ícone = "Snapshot"; frase = "falha ao capturar imagem".

**Justificativa:** "Snapshot" é o rótulo que aparece nos players e nos VMS BR e cabe em botão
estreito da barra de vídeo (Fase 4 — espaço é restrito ali). Em mensagem de erro, o verbo
português lê melhor.

---

## D-008 — 关闭: tradução dependente de contexto

**Decisão:** 关闭 → "Fechar" quando fecha diálogo/janela; "Desativar" quando é o estado oposto de
开启 em um switch; "Encerrar" quando é fechar um stream (`关闭流`).

**Alternativas descartadas:** uma tradução única.

**Justificativa:** 66 ocorrências, com os três sentidos presentes. Uma tradução única produziria
"Fechar" em um `el-switch` de ativação, que é errado. Implementação: o dicionário de tradução
usa a **string completa** como chave (`关闭流` ≠ `关闭`), então o contexto fica resolvido nas
frases; as ocorrências isoladas de `关闭` foram revisadas manualmente por arquivo.

---

## D-009 — 角色 → "Perfil"

**Decisão:** "Perfil"; e 个人中心 → "Meu perfil" fica **"Minha conta"** para não colidir.

**Alternativas descartadas:** "Papel" (tradução literal de role, não usada em produto BR);
"Função" (colide com "função" de código nos comentários traduzidos).

---

## D-010 — Tianditu: manter, mas isolar e documentar como bloqueio de produção

**Decisão:** **não** trocar o provedor de mapa nesta missão. Manter o script, mover a
`tk` para variável de ambiente e registrar como risco de produção no relatório final.

**Alternativas descartadas:** (a) trocar por Leaflet + OpenStreetMap agora — é reescrever
`src/views/qs/map/index.vue` (186 ocorrências CJK, integração de marcadores, heatmap e trajeto),
o que é **mudança de lógica**, explicitamente fora do escopo desta missão; (b) remover a tela de
mapa — perda de funcionalidade sem autorização.

**Justificativa:** `index.html:14` carrega
`http://api.tianditu.gov.cn/api?v=4.0&tk=45bcf1e117a1e74f6b0815dc881ced18` — serviço de mapas do
governo chinês, via **HTTP puro** (mixed content sob HTTPS), com token de terceiro **hardcoded no
repositório**, e sem cobertura de arruamento no Brasil. É inviável em produção brasileira, mas a
substituição é um projeto próprio. Entregue como risco P0 no `RELATORIO-TRADUCAO.md` com o plano
sugerido (Leaflet + OSM ou Google Maps JS API).

---

## D-011 — 大屏监控 → "Painel de monitoramento"

**Decisão:** o item de menu `大屏监控` (`src/router/index.ts:106`) vira "Painel de monitoramento";
a rota `/qs/dashboard` mantém o path.

**Justificativa:** "Monitoramento em telão" é literal e feio; "Dashboard" já é usado
coloquialmente para a home. "Painel" é o termo Digifort/Intelbras para videowall.

---

## D-012 — Dados transacionais de exemplo: esvaziar, não traduzir

**Decisão:** remover os `INSERT` de `sys_oper_log` (1.478 linhas), `sys_logininfor` (98),
`sys_job_log` (29), `gen_table` (3) e `gen_table_column` (20) do `ry-cloud.sql`.

**Alternativas descartadas:** traduzir esses inserts.

**Justificativa:** são logs de desenvolvimento do autor original, não seed de produto. Contêm
**dados pessoais reais** (o nome `王林` aparece 39 vezes, além de IPs e user-agents), o que é
um problema de LGPD ao distribuir o dump. Um banco novo deve nascer com logs vazios. Isso também
elimina 59% do CJK do arquivo SQL sem traduzir uma linha.

---

## D-013 — Nome dos usuários seed: `admin` / `qsnvr`

**Decisão:** `sys_user.nick_name` do admin passa de `若依` para `Administrador`; o segundo
usuário (`ry` / `若依`) passa a `qsnvr` / `Usuário de teste`. Senhas e hashes **não** alterados.

**Justificativa:** nomes próprios chineses no seed aparecem no navbar e na lista de usuários.
Não toquei em `user_name` do `admin` porque a documentação e o login de teste dependem dele.

---

## D-014 — Tradução aplicada por dicionário determinístico com match mais longo primeiro

**Decisão:** implementar a tradução como um script Python (`i18n/aplicar-traducao.py`) que carrega
`i18n/dicionario-cjk-ptbr.json` e substitui **runs CJK completos**, tentando sempre a chave mais
longa antes das curtas.

**Alternativas descartadas:** (a) edição manual arquivo por arquivo — 231 arquivos e 10.833
ocorrências, com `device/index.vue` de 15.980 linhas; inviável e propenso a erro de digitação em
strings repetidas; (b) `sed` por termo isolado — produziria frases Frankenstein
(`设备名称` → "DispositivoNome") e corromperia strings onde o mesmo caractere tem outro sentido.

**Justificativa:** substituir o run inteiro garante que `设备名称` case com a entrada
`设备名称 → "Nome do dispositivo"` e nunca seja montado a partir de `设备` + `名称`. O script é
idempotente, reportável (lista o residual a cada execução) e reexecutável, o que permite iterar
até `grep` CJK = 0. O dicionário fica versionado e auditável — é o artefato de revisão
linguística, não o diff de 231 arquivos.

---

## D-015 — Ambiente local: infra em Docker, módulos Java via Maven no host

**Decisão:** subir MySQL 5.7, Redis e Nacos com `docker/docker-compose.yml`; compilar e rodar os
módulos Spring Boot no host com JDK 17 + Maven; frontend com `npm run dev`.

**Alternativas descartadas:** (a) `docker-compose up` de tudo — os `dockerfile` de
`docker/ruoyi/*/` fazem `COPY ./jar/<módulo>.jar`, ou seja **exigem os jars já compilados**;
sem Maven o compose dos módulos nem constrói. Além disso `docker/copy.sh` está quebrado (aponta
para `../sql/ry_20260402.sql` e `../sql/ry_config_20260311.sql`, que não existem — os arquivos
são `ry-cloud.sql` e `ry-config.sql` — e para `../ruoyi-ui/dist`, quando a pasta é
`ruoyi-qs-nvr-ui`). Registrado em `BUGS-ENCONTRADOS.md`. (b) Rodar tudo no host — exigiria
instalar MySQL e Redis nativos no Windows.

**Justificativa:** híbrido é o caminho mais curto para um sistema funcional: infra
containerizada é confiável, e rodar os jars no host dá controle de qual subconjunto de módulos
subir (o compose lista 16 serviços de aplicação; as telas principais precisam de 4).

---

## D-016 — Subconjunto de módulos para validação

**Decisão:** subir `ruoyi-gateway` (8080), `ruoyi-auth` (9200), `ruoyi-modules-system` (9201),
`ruoyi-modules-qs` (9205) e `ruoyi-modules-zlm` (8090). Não subir dahua/haikang/haikang-isup/
gb28181/jt1078/onvif/gen/job/file/monitor na validação.

**Justificativa:** gateway+auth+system cobrem login, menu, dicionários e todas as telas de
sistema; `qs` cobre dispositivos/alarmes/mapa/região/grupo; `zlm` cobre servidor de mídia,
gravações e planos de gravação. Os módulos de SDK (Hikvision/Dahua) exigem bibliotecas nativas
`.dll`/`.so` do fabricante e hardware real — não sobem sem dispositivo, e sua ausência não
impede a validação das telas (as chamadas falham com erro tratado, que é justamente um bom
teste de mensagem traduzida). Módulos ausentes registrados como `[LACUNA]` no relatório.

---

## D-017 — ZLMediaKit: container adicional fora do compose original

**Decisão:** adicionar um serviço ZLMediaKit ao ambiente local via container
(`zlmediakit/zlmediakit:master`) e apontar `zlm_media_server` para ele.

**Justificativa:** o `docker/docker-compose.yml` **não tem** serviço ZLMediaKit, apesar de o
README listá-lo como componente e de `zlm_media_server` já vir populado com
`192.168.31.12:8092` e secret `hxkj_zlm` (`sql/ry-cloud.sql:3067`). Sem ele, o módulo `ruoyi-zlm`
sobe mas nenhuma tela de vídeo funciona. Isso é lacuna do projeto original, não da tradução.

---

## D-018 — Título da página: `document.title` derivado do `.env`

**Decisão:** manter o mecanismo (`src/utils/dynamicTitle.ts:10` concatena
`settingsStore.title + ' - ' + defaultSettings.title`) e mudar só a origem do valor
(`VITE_APP_TITLE`).

**Justificativa:** mudança mínima; o mecanismo já é correto.

---

## D-020 — Stack de fontes latina

**Decisão:** em `src/assets/styles/index.scss:14`, trocar
`Helvetica Neue, Helvetica, PingFang SC, Hiragino Sans GB, Microsoft YaHei, Arial, sans-serif`
por `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Helvetica, Arial,
"Noto Sans", sans-serif`.

**Justificativa:** o stack original prioriza três fontes CJK. Em Windows pt-BR, `PingFang SC` e
`Hiragino Sans GB` não existem e `Microsoft YaHei` existe mas tem métricas desenhadas para
ideogramas — o latim sai com espaçamento irregular. O novo stack usa a fonte de sistema em cada
plataforma, que é o padrão do Element Plus.

---

## D-021 — Rótulos de formulário: `label-width` ampliado + quebra de linha

**Decisão:** dois movimentos combinados. (a) Regra global em `pt-br.scss` permitindo que
`.el-form-item__label` quebre em duas linhas (`white-space: normal`, `height: auto`). (b) Ampliar
mecanicamente os `label-width` dimensionados para ≤5 ideogramas: 68→108, 70→110, 80→120, 85→128,
90→136, 100→150 px. **63 ocorrências em 38 arquivos.**

**Alternativas descartadas:** (a) só a regra CSS — os rótulos quebrariam em duas linhas em quase
todo formulário, deixando a coluna de campos desalinhada e a tela mais alta; (b) só ampliar os
px — sem a rede de segurança do CSS, qualquer rótulo que eu subestimei vaza por cima do input;
(c) `label-position="top"` global — mudaria o desenho de todas as telas, muito além do necessário.

**Justificativa:** `label-width="68px"` cabe `设备名称` (4 ideogramas) mas não "Nome do
dispositivo". Ampliei apenas ≤100px porque de 120px para cima os rótulos do produto já caberiam.
A regra CSS cobre o que escapou da estimativa.

---

## D-022 — Toolbar de tabela: botões quebram linha em vez de vazar

**Decisão:** `.el-row.mb8 > .el-col { display:flex; flex-wrap:wrap; gap:8px }`.

**Justificativa:** é a vítima clássica citada na missão. "Novo | Editar | Excluir | Exportar |
Importar" ocupa mais que o dobro de `新增|修改|删除|导出|导入`. Sem `flex-wrap`, os últimos botões
saem da área visível em telas de 1366px. Com quebra, empilham em duas linhas.
`margin-left: 0` no `.el-button + .el-button` evita margem dupla junto ao `gap`.

---

## D-023 — Colunas de tabela: `width` → `min-width` só onde o rótulo não cabe

**Decisão:** converter `width` para `min-width` em `el-table-column` quando **todas** as
condições valem: a coluna tem `label`; a largura fixa está entre 80 e 220 px; e o rótulo em PT-BR
não cabe nessa largura (estimativa de 7,5 px/caractere + 24 px de padding).
Resultado: **61 colunas convertidas, 144 mantidas fixas.** Mais a regra CSS que deixa o cabeçalho
quebrar em duas linhas.

**Alternativas descartadas:** (a) converter todas as ~300 colunas — geraria scroll horizontal em
tabelas que hoje caibam, e `width="55"` é a coluna de checkbox, que **deve** ficar fixa;
(b) apenas ampliar os valores fixos — obriga a chutar um número por coluna e ainda quebra em
resoluções diferentes; `min-width` deixa o Element Plus distribuir o espaço sobrante.

**Justificativa:** a conversão é condicional e medida, não uma varredura cega. Exemplo real:
`label="Status do dispositivo"` (21 caracteres ≈ 181 px) num `width="110"` — cortava.

---

## D-024 — Menu lateral: garantir que o item não empurre a largura

**Decisão:** `overflow:hidden; text-overflow:ellipsis; white-space:nowrap; min-width:0` no `span`
de `.el-menu-item` e `.el-sub-menu__title`.

**Justificativa:** `sidebar.scss:75-76` já tem `text-overflow: ellipsis` no seletor do tema, mas
o `span` interno sem `min-width: 0` continua participando do cálculo de largura do flex e
empurra o container. Itens como "Programação de gravação" e "Cascateamento GB28181" são os casos
concretos.

---

## D-025 — Rodapé de diálogo, cards e paginação com quebra

**Decisão:** `flex-wrap: wrap` + `gap` em `.el-dialog__footer` e `.pagination-container
.el-pagination`; `overflow-wrap: break-word` em `.el-card__header` e nos
`.el-descriptions__label/content`.

**Justificativa:** "Total de N registros" + "N/página" é bem mais largo que `共 N 条`, e as telas
de detalhe (`el-descriptions`) têm rótulos longos como "Velocidade máxima noturna". Sem quebra,
o valor é empurrado fora da célula.

---

## D-026 — Módulos Java rodam em container Linux, não no host Windows

**Decisão:** reverter a parte "rodar os jars no host" do D-015. Os cinco módulos rodam em
containers `eclipse-temurin:17-jre` na rede do Compose, com o jar montado do host.

**Alternativa descartada:** rodar no host (plano original do D-015).

**Justificativa — problema medido, não suposto.** Todo módulo morria na inicialização com:

```
java.io.IOException: Unable to establish loopback connection
  at sun.nio.ch.PipeImpl$Initializer.run(PipeImpl.java:103)
  at sun.nio.ch.WEPollSelectorImpl.<init>(WEPollSelectorImpl.java:78)
  at java.nio.channels.Selector.open(Selector.java:295)
Caused by: java.net.SocketException: Invalid argument: connect
  at sun.nio.ch.UnixDomainSockets.connect0(Native Method)
```

Isolei com um programa mínimo de 12 linhas (`SelTest.java`) que só chama `Selector.open()`:
falha igual, fora de qualquer contexto do projeto. A causa é o JDK 17+: no Windows,
`sun.nio.ch.PipeImpl` cria o par de sockets do selector via **AF_UNIX**, e nesta máquina a
chamada `connect` em AF_UNIX retorna `EINVAL`. Descartei as hipóteses usuais com evidência:
`java.io.tmpdir` é curto (`C:\Users\...\Temp`, 40 caracteres, bem abaixo do limite de 108 bytes
do AF_UNIX) e forçar `-Djava.io.tmpdir=C:\qstmp` não mudou nada; a faixa de portas dinâmicas está
livre (32768 + 28232 portas, exclusões pequenas). Sobra bloqueio de AF_UNIX por software de
endpoint protection — comum em Windows corporativo e fora do alcance deste projeto.

Não é problema do código nem da tradução: **`mvn -DskipTests clean package` conclui com exit 0 e
gera os 38 jars**, inclusive os 101 arquivos alterados pela tradução. Em container Linux o
AF_UNIX funciona e os módulos sobem.

**Custo aceito:** o bind mount de jars de ~110–120 MB pelo sistema de arquivos do Docker Desktop
para Windows é lento (carregamento de classes leva minutos na primeira subida). Aceitável para
validação. Para uso recorrente, o caminho é assar o jar na imagem (`COPY`) em vez de montá-lo,
como fazem os `dockerfile` de `docker/ruoyi/*/`.

---

## D-027 — Credenciais da infra local seguem o seed do Nacos, não o compose original

**Decisão:** MySQL `root`/**`haoxin`** e Redis com `requirepass `**`123456`**.

**Justificativa:** o seed do Nacos (`sql/ry-config.sql`, config `ruoyi-system-dev.yml`) traz
`password: haoxin` para o MySQL e `password: 123456` para o Redis — enquanto
`docker/docker-compose.yml:38` define `MYSQL_ROOT_PASSWORD: password` e
`docker/redis/conf/redis.conf:1` deixa `requirepass` **comentado**. Ou seja, o ambiente Docker
publicado pelo projeto nunca poderia se conectar com a configuração que ele mesmo semeia
(registrado como B-011 em `BUGS-ENCONTRADOS.md`). Alinhar a infra às credenciais do seed é a
opção que **não** exige editar configuração traduzida.

---

## D-028 — Sidebar 200px → 248px

**Decisão:** `$base-sidebar-width` e `$sideBarWidth` de 200px para 248px em
`src/assets/styles/variables.module.scss`.

**Justificativa (medida no navegador):** com sidebar de 200px, o `span.menu-title` recebe
apenas **116px**. "Programação de gravação" precisa de **161px** só de texto; "Cascateamento
GB28181" precisa de 154px. Os itens vinham cortados. Em 248px o slot passa a ~164px e os
rótulos couberam — verificado: os 6 itens de menu que apareciam cortados na auditoria
desapareceram da lista.

**Efeito colateral tratado:** `sidebar.scss:108` e `:175` forçam
`min-width: $base-sidebar-width !important` nos itens de submenu. Com 248px, item + padding
(`0 20px 0 48px`) passou a 264px dentro de uma sidebar de 248px — 16px de vazamento em cada
item de submenu. Corrigido em `pt-br.scss` com `min-width: 0 !important` sob `#app` (a regra
original tem especificidade maior).

---

## D-029 — Reverter `width` → `min-width` nas colunas de tabela

**Decisão:** desfazer o D-023. As colunas voltam a ter **largura fixa**, apenas ampliada até um
teto de 175px, e **nunca reduzida**. Fórmula:
`nova = max(original, min(necessário_para_o_rótulo, 175))`.

**Justificativa — dois defeitos reais que eu mesmo introduzi, encontrados medindo:**

1. `min-width` faz a tabela crescer além do container. Em `/system/user` a tabela passou a
   pedir **925px** dentro de um container de **485px**, com o cabeçalho cortado. Com largura
   fixa a tabela caibe e, quando não caibe, o Element Plus dá scroll horizontal — que é o
   comportamento normal e legível.
2. A fórmula da primeira versão era `min(max(needed, w), TETO)`, que **encolhia** colunas
   maiores que o teto: a coluna "Ações" de `views/monitor/job/index.vue` foi de 280px para
   175px, apertando 4 botões. Agora `max(w, min(needed, TETO))` garante que nunca reduz.

Complemento: 140 colunas de dado simples ganharam `show-overflow-tooltip`, então valor longo
ellipsa com tooltip em vez de cortar.

**Lição registrada:** o ajuste de layout da Fase 4 foi feito por estimativa e estava errado em
dois pontos. Só a medição em navegador (`scrollWidth` vs `clientWidth` em 24 rotas) revelou.

---

## D-030 — Limitar o pane de árvore do splitpanes a 300px

**Decisão:** em `pt-br.scss`, `.splitpanes--vertical > .splitpanes__pane:first-child
{ flex: 0 1 auto; max-width: 300px }` e `:last-child { flex: 1 1 auto }`.

**Justificativa — bug pré-existente do projeto, agravado pela tradução.** As telas com árvore
+ tabela (`system/user`, `qs/common/region`, `qs/common/group`, `qs/live`, `qs/map`,
`zlm/*Playback`) declaram `<pane size="16">` e `<pane size="84">`, e o componente emite
`style="width: 16%"` / `width: 84%`. **Mas os panes renderizavam 50%/50%** — medido: 507px cada
num container de 1020px. Em chinês a tabela ainda caibe em metade da tela; em português não.

Confirmei experimentalmente no navegador que `flex: 0 0 <o width inline>` produz o resultado
correto (163px/857px), enquanto `flex-shrink: 0`, `flex: 0 0 auto` e `flex-basis: auto` levam
os dois panes a 1020px — ou seja, o `width` inline não está sendo considerado no cálculo do
flex. Como não é possível expressar o valor por pane em CSS puro, adotei o teto de 300px na
árvore, que é determinístico e independente do cálculo do componente.

**Resultado medido:** panes 300px/714px; a área da tabela subiu de 485px para 692px.

**Alternativa descartada:** corrigir o `splitpanes` (trocar o cálculo por `flex-basis`) — é
mudança de lógica em dependência de terceiro, fora do escopo. Registrado como B-012.

---

## D-031 — Reprocessar o frontend do zero em vez de remendar o texto

**Decisão:** ao descobrir os artefatos de concatenação (`IPEndereço`, `SD Cartão SD`), restaurar
`src/` ao commit original e **reexecutar todo o pipeline** com o dicionário corrigido, em vez de
aplicar correções sobre o texto já traduzido.

**Alternativa descartada:** um script de "conserto" que insere espaço antes de valores conhecidos
do dicionário. Cheguei a escrevê-lo: apontou **430 inserções em 42 arquivos**, mas produzia
`"IP Endereço"` (ordem chinesa preservada) quando o correto é `"Endereço IP"`, e não resolvia
`"SD Cartão SD"`. Consertar texto traduzido só empilha aproximações.

**Justificativa:** o pipeline é determinístico e idempotente, então reprocessar é barato
(segundos) e o resultado é auditável — o dicionário passa a ser a única fonte da verdade.
Formalizei em três scripts para que qualquer pessoa reproduza:
`i18n/refazer-frontend.sh` (orquestra), `i18n/edicoes-manuais.py` (locale do moment, stack de
fontes, largura da sidebar, `.env`) e `i18n/layout-ptbr.py` (label-width, largura de coluna,
tooltip).

---

## D-032 — Ampliar o escopo do backend para B6 e B7 (mensagens de resposta e rótulos de enum)

**Decisão:** acrescentar dois grupos ao `traduzir-backend.py`, além de B1–B5:

- **B6** — strings que viram corpo de resposta HTTP **sem** passar por `AjaxResult.error`,
  `R.fail` ou exceção: atribuição a variável de mensagem (`msg = "..."`), `setMsg`/`setMessage`,
  `renderString`/`webFluxResponseWriter`, e `@Xss(message=...)`. **51 linhas.**
- **B7** — rótulos de `enum` de domínio (`NOME("codigo", "rótulo")`), que são serializados na
  resposta e renderizados em `<el-select>` e coluna de tabela. **106 linhas.**

**Justificativa — encontrado rodando o sistema, não lendo o código.** Os grupos B1–B5 foram
definidos por padrão de chamada, e por isso deixaram passar três casos que aparecem na tela:

1. `ruoyi-gateway/.../GatewayExceptionHandler.java:40,49` — `msg = "服务未找到"` e
   `msg = "内部服务器错误"`. É uma atribuição a variável local; nenhum dos meus padrões casava.
   Resultado visível: o console do navegador enchia de
   `Uncaught (in promise) Error: 服务未找到` sempre que o gateway tentava rotear para um módulo
   que não está no ar.
2. `ruoyi-common-core/.../BaseController.java:68` — `rspData.setMsg("查询成功")`. Esse é o `msg`
   de **toda listagem paginada do sistema**, ou seja, chinês em cada resposta de tabela.
3. `ruoyi-modules/ruoyi-qs/.../DeviceTypeEnum.java` (98 rótulos), `IndustryCodeTypeEnum.java`
   (27), `NetworkIdentificationTypeEnum.java` (9), `LiveStreamType.java` (14),
   `UserStatus.java` (3) — a taxonomia GB28181 usada nos selects de cadastro de dispositivo.

**Alternativa descartada:** traduzir todos os 16.343 literais CJK do backend. Continua sendo
errado — quebraria os bindings JNA dos SDKs (D-004). O ajuste correto foi **adicionar padrões**,
não abandonar o critério.

**Lição:** definir escopo por padrão sintático é frágil. A varredura que encontrou esses casos
(`scratchpad/leaks.py`) busca por *função* — "o que pode virar corpo de resposta" — em vez de por
chamada específica, e é o que eu usaria desde o início.

---

## D-033 — Corrigir a sobrescrita de datasource por módulo

**Decisão:** no `infra/docker-compose.yml`, `system` recebe
`--spring.datasource.dynamic.datasource.master.url` e `qs`/`zlm` recebem
`--spring.datasource.url`.

**Justificativa:** os módulos não usam o mesmo formato de configuração de banco (B-013). Eu havia
aplicado só a forma `dynamic`, então `qs` e `zlm` continuaram apontando para `localhost:3306` —
dentro do container isso é o próprio container. Sintoma:
`CannotGetJdbcConnectionException: Communications link failure` em
`MediaServerMapper.getAllOnlineMediaServe` e em toda consulta desses dois módulos.

---

## D-034 — Formulário de busca inline: rótulo acima do campo

**Decisão:** em `.el-form--inline`, o `el-form-item` passa a `flex-direction: column` (rótulo em
cima, campo embaixo) e o `label-width` inline do Element Plus é neutralizado com
`width: auto !important`.

**Justificativa — o defeito que o usuário reportou com captura de tela.** A barra de busca do
RuoYi é `<el-form :inline="true" label-width="108px">`. Minha regra global do D-021
(`white-space: normal` no rótulo) fazia rótulos como "Nome do dispositivo" e "Status do
dispositivo" quebrarem em **duas linhas dentro de uma coluna de 108px**, sobrepondo o campo e
empurrando os botões Buscar/Redefinir por cima do rótulo. Em chinês (4 ideogramas) o problema não
existia.

Corrigi também o D-021, que agora só vale para formulário em coluna
(`.el-form:not(.el-form--inline)`) — em diálogo a quebra do rótulo continua sendo a rede de
segurança correta.

**Medição depois da correção** (`/device`, `/alarm`, `/system/dict`, `/mediaServer`,
`/system/user`, carga limpa em cada uma):

| Métrica | Resultado |
|---|---:|
| Rótulos em duas linhas | **0** |
| Rótulos cortados | **0** |
| Sobreposições rótulo × campo | **0** |
| Overflow horizontal de página | **0** |

**Alternativa descartada:** `label-position="top"` no markup de cada formulário de busca — mesmo
efeito, mas exigiria editar ~40 arquivos em vez de uma regra.

---

## D-035 — Passo de polimento para strings "sanduíche"

**Decisão:** criar `i18n/polir-ptbr.py`, uma lista explícita de 16 substituições exatas aplicada
depois da tradução, e encaixá-la em `refazer-frontend.sh`.

**Justificativa:** a substituição por *run* não consegue reordenar quando o original **intercala**
ASCII entre dois runs CJK. Exemplos reais que chegavam à tela:

| Original | Saída errada | Corrigido |
|---|---|---|
| `请输入cron执行表达式` | "Digite cron Expressão cron" | "Digite a expressão cron" |
| `"系统接口" + code + "异常"` | "Servidor500Falha" | "Erro 500 no servidor" |
| `确认要"+text+""+nome+"任务吗` | `Confirma "X""Y"esta tarefa?` | `Confirma X a tarefa "Y"?` |
| `尝试检查URL的错误` | "Verifique se há URL algum erro no endereço" | "Confira se a URL está correta" |
| `最近100年内只有上面` | "Últimos 100 Dentro do ano há apenas as" | "Nos próximos 100 anos há apenas as" |

**Como foram encontradas, e não por leitura aleatória:** um script comparou cada linha do commit
original contra a linha correspondente do arquivo traduzido, procurando o padrão
`CJK{2,} ASCII{2,40} CJK{2,}`. Deu 471 linhas, das quais 206 fora de comentário e 165 em contexto
de UI (`placeholder=`, `label=`, `.confirm(`, `ElMessage`…). Um segundo scan, agora sobre o código
**traduzido**, filtrou as que realmente saíram malformadas — `Digite <ascii> <Maiúscula>`,
`'"esta/este`, espaço duplo em literal — chegando a **12 linhas**, mais 2 já corrigidas antes.

**Alternativa descartada:** inserir espaço antes de valores conhecidos do dicionário. Cheguei a
escrever: 430 inserções em 42 arquivos, mas produzia "IP Endereço" (ordem chinesa mantida) onde o
certo é "Endereço IP". Ver D-031.

---

## D-036 — Correção da auditoria de rotas

**Registro de erro meu:** a auditoria de layout que reportei como "24 rotas, todas limpas" usava
caminhos `/qs/device`, `/qs/alarm`, `/zlm/mediaServer` etc. **Esses caminhos são 404 nesta
aplicação** — as rotas reais vêm de `sys_menu` e são `/device`, `/alarm`, `/mediaServer`,
`/common/region`, `/recordPlan`, `/live`, `/map`… Ou seja, as telas de domínio NVR apareceram
"limpas" porque eu estava medindo a página de erro 404, não a tela.

**O que passei a fazer:** obter a lista de rotas do próprio menu lateral renderizado
(`[...document.querySelectorAll('.sidebar-container a')].map(a => a.getAttribute('href'))`) em vez
de deduzir do sistema de arquivos, e medir cada tela com **carga limpa** — o `keep-alive` do
tags-view mantém telas anteriores no DOM e contamina a medição quando se navega por `pushState`.

---

## D-037 — Subir os módulos de SDK e traduzir seus rótulos de runtime (grupo B8)

**Decisão:** reverter parte do D-016 e do D-004. Os módulos `haikang` (9204), `dahua` (9207) e
`onvif` (9208) passam a subir, e seus rótulos de runtime entram no escopo de tradução como
**grupo B8**, restrito às camadas `service/`, `controller/` e `callback/` e excluindo os arquivos
de binding (`HCNetSDK.java`, `NetSDKLib.java`, `HCISUP*.java`, `ToolKits.java`).
**476 linhas em 5 arquivos.**

**Justificativa:** no D-016 excluí esses módulos porque "exigem `.dll`/`.so` do fabricante e
hardware". Estava errado em parte: as bibliotecas **Linux** estão no repositório
(`ruoyi-modules/ruoyi-{haikang,dahua}/lib/linux/`, 136 arquivos nativos). Com os dispositivos
reais do cliente disponíveis, subir os módulos era possível — e necessário.

Com eles rodando, apareceu o que o D-004 havia deixado de fora: os SDKs **geram rótulos em
runtime** e os devolvem no JSON. A tela de informações do dispositivo mostrava
`cameraType: "本地"`, `statusDesc: "正常"`, `attrDesc: "默认"`. Nenhum dos padrões B1–B7 pegava,
porque são atribuições diretas (`statusDesc = "..."`), `return "..."` de método auxiliar de
descrição, e ternários.

**Como delimitei sem risco:** o perigo de traduzir esses módulos é quebrar os bindings JNA, onde
literais são nomes de campo de `struct` nativa. Por isso B8 tem filtro de caminho
(`b8_permitido()` em `traduzir-backend.py`): só camadas de serviço, nunca binding. Verificação:
os 3 módulos sobem, carregam o SDK e conversam com os equipamentos reais depois da tradução.

---

## D-038 — Corrigir o `libjnidispatch.so` do Hikvision em vez de trocar a versão de JNA

**Decisão:** extrair o `libjnidispatch.so` do `jna.jar` vendorizado e limpar o bit `PF_X` do
cabeçalho `PT_GNU_STACK` (`infra/preparar-jna.py`), apontando
`-Djna.boot.library.path=/app/jna`.

**Justificativa:** o módulo Hikvision não subia:

```
java.lang.UnsatisfiedLinkError: /tmp/jna...tmp: cannot enable executable stack
as shared object requires: Invalid argument
```

Diagnóstico: `ruoyi-haikang` traz um `jna.jar` vendorizado com **JNA 3.0.9 (2008)**, cujo
`libjnidispatch.so` declara `PT_GNU_STACK` com flags `0x7` (RWX). Kernels atuais recusam habilitar
stack executável. O módulo `dahua` traz **JNA 5.4.0** e não tem o problema — foi a comparação
entre os dois que localizou a causa.

**Alternativas descartadas:** (a) trocar por um `libjnidispatch.so` novo do sistema — JNA valida
a versão e falharia com *version mismatch*; (b) subir a dependência para JNA 5.x no `pom` — mexe
em dependência de um módulo que faz binding nativo de SDK proprietário, com risco de
incompatibilidade de assinatura que só apareceria em runtime; (c) `execstack -c` — exigiria
instalar o pacote `prelink` numa imagem customizada.

Manter a versão exata e apenas limpar um bit do ELF é a mudança mínima. Resultado: módulo sobe em
28s e conversa com o NVR e a câmera reais.

---

## D-039 — Corrigir a codificação da URL RTSP (mudança de lógica, autorizada pelo escopo)

**Decisão:** adicionar `encodeUserInfo()` em `HaiKangServiceImpl` e `DaHuaServiceImpl` para
percent-encode de usuário e senha na URL RTSP.

**Justificativa:** é mudança de lógica, o que o escopo original proibia — mas o pedido passou a
ser "fazer todas as funcionalidades de dispositivos funcionarem", e sem isso o stream ao vivo
não funciona para **nenhuma** senha que contenha `@`, que é o caso do ambiente do cliente.
Reproduzido: a API devolvia `rtsp://admin:rfw280205@@172.25.253.108:554/...`. Registrado como
B-015.

---

## D-040 — Adicionar porta RTSP ao cadastro e liberar a porta de serviço

**Decisão:** implementar `rtspPort` em todas as camadas e remover o `disabled` do campo de porta
de serviço no formulário.

**Justificativa:** pedido explícito do cliente, apoiado em medição. No ambiente real **nenhuma**
das portas coincide com o padrão que o sistema assume:

| Dispositivo | Porta de serviço (SDK) | Porta RTSP |
|---|---:|---:|
| NVR Hikvision | 7730 (padrão 8000) | **7732** |
| Câmera Hikvision | 8000 | 554 |
| Intelbras/Dahua | 37777 | **37755** |

O campo de porta vinha `disabled` no formulário (`device/index.vue:525`) e sempre enviava o
padrão do fabricante, então um equipamento fora da porta padrão simplesmente não podia ser
cadastrado pela interface. E a porta RTSP era literal `554` no código (B-018).

**Camadas alteradas:** `QsDevice.rtspPort` · `QsDeviceMapper.xml` (resultMap, select, insert,
update) · coluna `qs_device.rtsp_port` default 554 · os dois construtores de URL RTSP, com
fallback 554 quando nulo · campo "Porta RTSP" no formulário para os tipos 7, 8 e 9.

**Alternativa descartada:** reaproveitar o campo `port` para os dois usos. São grandezas
diferentes — a porta de serviço do SDK e a porta RTSP coexistem no mesmo equipamento.

---

## D-041 — `command` do Compose em forma de lista, nunca string

**Decisão:** todos os oito serviços Java passam a declarar `command` como **lista** YAML, um
argumento por item.

**Justificativa — bug meu, custou horas (B-020).** Com `command` como string, o Compose divide o
valor com regras de shell e o `&` da query string do JDBC **encerra o comando**:

```json
["java","-jar","...jar", "…", "--spring.datasource.url=jdbc:mysql://mysql:3306/ry-cloud?useUnicode=true"]
```

Tudo depois do primeiro `&` foi descartado **sem erro nem aviso** — inclusive os três
`--media.*`. Consequência em cascata: o módulo `ruoyi-zlm` seguiu lendo `media.ip` do Nacos
(`192.168.31.12`), reescreveu `zlm_media_server` com esse IP e entrou em laço de
`Connect timed out`; na tela o sintoma era "Nenhum nó disponível". Três saltos entre causa e
sintoma.

**Lição:** em Compose, qualquer argumento que contenha `&`, `|`, `;` ou `>` exige a forma de
lista. Conferir o resultado com `docker inspect <container> --format '{{json .Config.Cmd}}'`
antes de depurar a aplicação.

---

## D-042 — Montar o diretório `target`, não o jar

**Decisão:** os volumes dos serviços Java montam `.../target:/app/target:ro` e o comando aponta
para `/app/target/<modulo>.jar`.

**Justificativa:** `mvn package` **recria** o arquivo, com novo inode. Um bind mount de arquivo
único continua apontando para o inode antigo, então o container segue executando o jar velho sem
nenhum aviso. Perdi um ciclo inteiro de diagnóstico achando que a tradução não havia sido
aplicada, quando o jar no container era de duas compilações antes — confirmado comparando o
timestamp visto de dentro (`15:09`) com o do host. Montar o diretório elimina a classe de erro.

---

## D-019 — `<html lang>` → `pt-BR`

**Decisão:** `index.html:2` de `lang="zh-CN"` para `lang="pt-BR"`.

**Justificativa:** afeta hifenização, corretor ortográfico do navegador, leitores de tela e a
heurística de tradução automática do Chrome (que hoje oferece "traduzir do chinês" numa página
em português).

---

## D-043 — Convergir `infra/zlm/config.ini` com o que o módulo empurra, em vez de tentar vencer a disputa

**Decisão:** o `config.ini` do ZLMediaKit passa a repetir exatamente os valores que
`ZLMMediaServerStatusManager.setZLMConfig` envia no startup — as 10 URLs de hook (via
`gateway:8080`), `alive_interval=10`, `timeoutSec=30`, `rtp_proxy.port_range=30500-40500`,
`protocol.continue_push_ms=3000` e `ffmpeg.snap`.

**Alternativas descartadas:**

1. *Deixar só o módulo configurar (config.ini mínimo).* Foi o estado inicial e é o que causava
   B-022: o módulo grava a config e manda o ZLM reiniciar; como o arquivo é bind mount, no
   restart o ZLM relê o disco e perde o que foi empurrado. O módulo detecta a divergência de
   novo e reinicia de novo — laço infinito.
2. *Só apontar os hooks no config.ini e ignorar o módulo.* Funciona (comprovado: o
   `on_server_started` chegou por esse caminho), mas o módulo sobrescreve na próxima reconexão,
   então a correção não é estável.
3. *Mexer no código do módulo para não reiniciar.* Alteraria lógica de terceiro sem necessidade:
   o restart é legítimo, o problema era só a divergência de valores.
4. *Montar o config.ini como leitura/escrita para o ZLM persistir.* Deixaria a configuração
   versionada divergir silenciosamente da que roda — o arquivo do repositório deixaria de ser a
   verdade.

**Justificativa:** com os dois lados combinando, a condição de restart
(`hook.enable==0 || alive_interval divergente`) nunca é satisfeita, o ZLM não reinicia, e o
arquivo do repositório continua sendo a fonte legível do que está valendo. O comentário no topo
da seção `[hook]` registra a obrigação de manter os dois em sincronia.

---

## D-044 — Muxagem sob demanda no ZLM (`hls_demand`, `ts_demand`, `fmp4_demand`)

**Decisão:** ligar `hls_demand=1`, `ts_demand=1` e `fmp4_demand=1`, mantendo `rtmp_demand=0` e
`rtsp_demand=0`.

**Alternativas descartadas:**

1. *Desligar HLS/TS/fMP4 (`enable_*=0`).* Cortaria as URLs de HLS e fMP4 que a API devolve; um
   player que use HLS deixaria de funcionar. Perda de funcionalidade real.
2. *Deixar como estava.* Sem os flags, o ZLM muxa **todo** stream simultaneamente em
   rtsp + rtmp/flv + hls + ts + fmp4. Com 16 canais isso multiplica o custo de CPU por ~5 sem
   ninguém consumindo os formatos extras.
3. *Ligar `rtmp_demand` também.* O HTTP-FLV que o player usa deriva do muxer rtmp; deixá-lo sob
   demanda acrescenta risco de latência no primeiro frame sem ganho equivalente.

**Justificativa:** nenhuma URL deixa de funcionar — o formato passa a ser montado quando alguém
pede. Antes da mudança havia 6 teardowns de sessão RTSP em 3 min; depois, com 16 canais no ar por
3 min, zero.

---

## D-045 — Segmento de gravação de 5 minutos

**Decisão:** `[record] fileSecond=300` em vez do default 3600 do ZLM.

**Alternativas descartadas:** *manter 3600* (uma hora por arquivo significa perder uma hora de
vídeo se um arquivo corromper, e deixa a lista de gravações grossa demais para localizar um
evento); *usar 60* (bom para teste, mas gera 1.440 arquivos por canal por dia).

**Justificativa:** 5 minutos é a granularidade usual em CFTV — 288 arquivos por canal por dia,
busca precisa e perda contida. Foi usado 60 s temporariamente apenas para validar a cadeia
completa hook → `zlm_cloud_record` sem esperar uma hora.

---

## D-046 — Supressão de alarme repetido no serviço do módulo `qs`, não em cada SDK

**Decisão:** a janela de supressão vive em `QsDeviceAlarmServiceImpl.insertQsDeviceAlarm`.

**Alternativas descartadas:**

1. *Em cada callback de SDK* (`AlarmDataParse` do Hikvision, `DaHuaServiceImpl`,
   `EHomeMsgCallBack` do ISUP). Três implementações para manter, com três comportamentos capazes
   de divergir.
2. *Índice único no banco.* Não expressa janela de tempo; e um `INSERT` recusado viraria erro no
   caminho do callback.
3. *Deixar como está e limpar depois com tarefa.* A tela continua inútil no intervalo, e o
   `cloudRecordTask` não cobre alarmes.

**Justificativa:** o caminho Feign `/add` é o ponto único por onde todos os SDKs passam, então uma
implementação cobre Hikvision, Dahua e ISUP. A primeira ocorrência sempre é gravada — a supressão
não pode esconder um evento novo, só a repetição dele.

---

## D-047 — `stream_ip` do servidor de mídia aponta para o IP de LAN do host

**Decisão:** `media.stream-ip` (e a coluna `stream_ip` de `zlm_media_server`) recebem o IP de LAN
da máquina que hospeda a stack, enquanto `media.ip` continua `zlmediakit` (nome interno).

**Alternativas descartadas:**

1. *Deixar `zlmediakit`.* É o nome DNS interno do Docker: a API respondia `code=200` e a URL
   entregue ao navegador era irresolvível — tela preta com a chamada dando sucesso.
2. *Usar `127.0.0.1`.* Funciona só no navegador da própria máquina; qualquer acesso da rede
   quebra.

**Justificativa:** `media.ip` e `stream_ip` têm públicos diferentes — o primeiro é consumido pelo
módulo dentro da rede Docker, o segundo entra na URL que o navegador do operador abre. Precisam
de valores diferentes. Ao migrar de máquina, este é um dos dois valores a ajustar (o outro é o
`hook-ip`, que continua `gateway`).

---

## D-048 — Frontend servido por nginx, não por `npm run dev`

**Decisão:** serviço `ui` no compose (nginx 1.27-alpine) servindo `ruoyi-qs-nvr-ui/dist`, com
`/prod-api/` encaminhado para `gateway:8080` (ver `infra/nginx/ui.conf`).

**Alternativas descartadas:**

1. *Manter `npm run dev` no host.* Era o que estava documentado. O servidor de
   desenvolvimento do Vite recompila sob demanda, não aplica cache de asset nem gzip, e
   depende de um terminal aberto — inadequado para uma máquina que fica ligada servindo o
   sistema.
2. *Servir o `dist` pelo próprio gateway (Spring Cloud Gateway).* Misturaria roteamento de
   API com entrega de arquivo estático e exigiria mexer no gateway.

**Justificativa:** o build de produção usa `VITE_APP_BASE_API='/prod-api'`, então o nginx só
precisa trocar o prefixo (`proxy_pass` terminando em `/`). O `index.html` vai com
`no-store` e os assets com hash ganham `immutable` por um ano — sem isso o navegador segura
o bundle antigo depois de um deploy. As URLs de vídeo **não** passam pelo nginx: o backend
entrega o endereço do ZLMediaKit direto (D-047), então não há proxy de mídia no caminho.

**Nota de porta:** `UI_PORT` em `infra/.env` existe para conviver com um `npm run dev` na
porta 80 durante testes. Em produção fica 80.

---

## D-049 — Transferir o cache `.m2` pela LAN em vez de baixar do Maven Central

**Decisão:** no primeiro build da máquina nova, enviar `~/.m2/repository` por `tar` sobre SSH.

**Alternativa descartada:** *deixar o Maven resolver da internet.* Medido: 5,3 MB de
dependência baixada em vários minutos, sem nenhum jar de módulo pronto. A árvore do RuoYi
tem centenas de artefatos; o build não terminaria em tempo aceitável.

**Justificativa:** 304 MB em **25 segundos** pela LAN. Não é sofisticado, mas é a diferença
entre um build de um minuto e um de uma hora, e o repositório local é idêntico ao remoto por
construção.

---

## D-050 — Camada de mapa própria (`src/utils/mapa.ts`) em vez de plugins de Leaflet

**Decisão:** um módulo com `criarMapa()`, `iconeDispositivo()`, `adicionarMenuContexto()` e
minimapa próprio, usado pelas três telas.

**Alternativas descartadas:**

1. *`leaflet-contextmenu` + `leaflet-minimap` via npm.* O primeiro exige construir o mapa com
   uma opção própria (`contextmenu: true`) e trazer CSS dele, para três itens de menu; o
   segundo está sem manutenção desde 2016. Duas dependências para pouco.
2. *Repetir o código nas três telas,* como estava com o Tianditu. Era justamente o que fazia
   a mesma lista de controles aparecer copiada em `map`, `dashboard` e `SelectMapPosition`.
3. *Manter `T.Control.MapType`.* Não faz sentido: com uma única camada base, um alternador de
   camadas é um controle vazio. Foi removido, e é a **única** funcionalidade visual que não
   tem equivalente — registrado aqui para não parecer esquecimento.

**Justificativa:** a superfície usada do Tianditu eram 13 APIs; concentrá-las num módulo faz
a troca acontecer em um lugar e deixa as três telas com o mesmo comportamento por
construção. O minimapa custou ~30 linhas (um segundo mapa sincronizado por `move`/`zoom`),
menos do que auditar um plugin abandonado.

**Ícones:** SVG inline em `data:` URI. Os originais vinham de um bucket na China com nome de
arquivo em chinês — não havia o que reaproveitar, e SVG local também elimina uma requisição
externa por marcador.

---

## D-051 — Segmento de gravação e supressão de alarme como parâmetro, não constante

**Decisão:** `record.fileSecond=300` no `config.ini` e
`qs.alarm.janela-supressao-segundos=60` (com `0` desligando) em vez de valores fixos no
código.

**Justificativa:** os dois são escolhas operacionais que variam por instalação — quem tem
disco sobrando pode querer segmento menor, quem tem um canal com defeito conhecido pode
querer janela maior. Fixar no código obrigaria recompilar para ajustar. O default de 60 s de
supressão foi escolhido com medição: a condição real do gravador gerava 58 alarmes/min e caiu
para 1/min, mantendo a primeira ocorrência de cada evento.

---

## D-052 — Stream publicado tem precedência sobre a flag `deviceStatus`

**Decisão:** em `MediaServerServiceImpl.streamPullPlay` e `rtpPlay`, consultar
`getStreamInfoByAppAndStreamWithCheck` **antes** do teste `deviceStatus == "OFFLINE"`, e só
aplicar o teste quando o stream não estiver publicado.

**Alternativas descartadas:**

1. *Tornar a sonda de status confiável* (aumentar o timeout de 3 s de
   `StreamDetector.detectSingle`, ou dar retry antes de gravar `OFFLINE`). Trata o sintoma no
   lugar errado e continua errado por construção: a sonda abre uma **segunda** sessão RTSP
   contra o mesmo gravador que o ZLM já está consumindo, e vários DVRs limitam sessões
   simultâneas. Ajustar o timeout muda a frequência do falso negativo, não a natureza dele.
2. *Não usar `deviceStatus` na reprodução.* Tentador, mas ele ainda serve para o caso em que
   não há stream: evita abrir um proxy contra um gravador comprovadamente inalcançável e
   esperar o timeout. O portão foi mantido — só deixou de ter a última palavra.
3. *Fazer a sonda pular dispositivos com stream publicado.* Corrige a flag, mas deixa a ordem
   errada de pé: qualquer outra origem de `OFFLINE` (por exemplo o handler de saída de stream
   em `MediaServerServiceImpl:389`) voltaria a barrar um canal que está no ar.

**Justificativa:** um stream publicado é evidência direta e atual de que o vídeo existe; a
flag é uma inferência de segunda mão, feita por outro processo, com timeout curto e por um
caminho de rede diferente. Quando as duas discordam, a evidência direta ganha. Medido em
11/08: 7 de 12 canais RTSP marcados `OFFLINE` estavam entregando 0,3–1,5 MB de vídeo em 5 s,
e a API recusava a reprodução deles com HTTP 500.

**Consequência aceita:** a flag deixa de ser capaz de bloquear a reprodução de um canal no ar.
Se um dia for preciso proibir a visualização de um dispositivo (manutenção, permissão), isso
tem de ser um campo próprio — `deviceStatus` é diagnóstico, não autorização.

## D-053 — Manter o EasyPlayer.js e buscar autorização escrita, em vez de trocar o player

**Decisão:** manter o EasyPlayer.js 5.6.2 como player do sistema e resolver a pendência de
licença por autorização escrita do fabricante (`support@tsingsee.com`), registrando o pedido
em `LICENCA-EASYPLAYER.md`.

**Contexto verificado:** os arquivos em `ruoyi-qs-nvr-ui/public/EasyPlayer/` são a
distribuição pública do próprio fabricante (`github.com/tsingsee/EasyPlayer.js`, pasta `js/`):
os dois `.wasm` são byte-idênticos e os três `.js` divergem apenas no último byte (`\n` vs
`\r\n`, fim de linha do Windows). O `-pro` do nome é variante de build do player H5 gratuito,
não a versão Pro paga dos SDKs nativos. Não há trava de execução: zero ocorrências de
`trial`, `unauthorized`, `activat*`, `authoriz*`, `allowedDomain` e `licenseKey`; os
identificadores `license*` pertencem ao caminho EME/DRM do hls.js embutido. O repositório,
porém, **não tem arquivo LICENSE** — daí a pendência.

**Alternativas descartadas:**

1. *Trocar por `mpegts.js` ou `hls.js` (Apache-2.0)*. Elimina a ambiguidade jurídica, mas
   custa H.265 via WebCodecs — e parte do parque instalado é H.265, que não decodifica em MSE
   puro no Chrome. Regressão funcional medida, para resolver um risco que provavelmente não
   existe.
2. *Seguir sem nenhuma providência*, apoiado no fato de o fabricante publicar em aberto e
   chamar de gratuito. Defensável, mas não sobrevive a auditoria de propriedade intelectual —
   e o produto será vendido a clientes que auditam.
3. *Comprar licença preventivamente*. Não há tabela de preços publicada e não há indício de
   que o H5 seja pago; comprar antes de perguntar inverte a ordem.

**Justificativa:** o risco real é documental, não técnico nem funcional. Pedir autorização
custa um e-mail e resolve de forma definitiva; trocar o player custa uma regressão de codec
para mitigar um risco que a evidência sugere ser inexistente. A troca fica como plano B, com
o custo já levantado, caso a resposta seja negativa ou não venha.
