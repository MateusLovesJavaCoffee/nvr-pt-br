# INVENTÁRIO DE STRINGS CJK — ruoyi-qs-nvr / ruoyi-qs-nvr-ui

Levantamento da Fase 1. Objetivo: mapear **onde** existe texto em chinês, sem traduzir nada.

- Data do levantamento: 2026-08-10
- Backend: `ruoyi-qs-nvr` @ `292e54f` (branch `feature/i18n-pt-br`)
- Frontend: `ruoyi-qs-nvr-ui` @ `d504f25` (branch `feature/i18n-pt-br`)
- Método: `grep -rP '[\x{4e00}-\x{9fff}]'` (faixa CJK Unified Ideographs) + script Python que
  extrai "runs" contíguos de CJK (`inventory.py`, `inventory_be.py` no scratchpad da sessão).
- Observação de ambiente: no Git Bash do Windows, `grep -P` falha com
  `-P supports only unibyte and UTF-8 locales`. **É obrigatório prefixar `LC_ALL=C.UTF-8`.**
  Todos os números abaixo foram obtidos com esse prefixo.

---

## 1. Totais consolidados

| Escopo | Arquivos | Linhas com CJK | Ocorrências de string CJK | Strings únicas |
|---|---:|---:|---:|---:|
| Frontend (`src/` + raiz, arquivos de texto) | 231 | 9.303 | 10.833 | 4.994 |
| Frontend (assets binários com CJK embutido) | 9 | — | — | — |
| Backend Java (literais `"..."` com CJK) | 1.261 | — | 16.343 | — |
| SQL `sql/ry-cloud.sql` | 1 | 2.485 | — | — |
| SQL `sql/ry-config.sql` | 1 | 95 | — | — |
| SQL `sql/ry_seata_20210128.sql` | 1 | **0** | — | — |

Distribuição de comprimento das 4.994 strings únicas do frontend:

| Caracteres | Qtd. strings |
|---|---:|
| 1–2 | 503 |
| 3–4 | 1.596 |
| 5–8 | 2.007 |
| 9–15 | 751 |
| 16–30 | 124 |
| 31+ | 13 |

Cobertura acumulada (por ocorrências): top 100 strings = 23,4% · top 400 = 41,1% ·
top 800 = 52,8% · top 3.000 = 81,6%. **Cauda longa acentuada** — ver implicação na Fase 2.

---

## 2. Frontend — por categoria

| Categoria | Arquivos | Linhas | Ocorrências |
|---|---:|---:|---:|
| `views/` NVR (`src/views/qs/`) | 10 | 3.968 | 4.443 |
| `types/` (JSDoc de tipos) | 32 | 814 | 1.220 |
| `views/` sistema (`src/views/system/`) | 20 | 940 | 1.031 |
| `views/` streaming (`src/views/zlm/`) | 15 | 769 | 895 |
| `api/` (comentários + alguns labels) | 32 | 593 | 676 |
| `components/` globais | 27 | 510 | 621 |
| `views/components/` (componentes NVR) | 13 | 473 | 535 |
| `views/tool/` (gerador de código) | 11 | 391 | 414 |
| `utils/` + validadores | 16 | 211 | 262 |
| `views/monitor/` | 4 | 194 | 206 |
| `views/` outras (login, register, 404, 401) | 6 | 87 | 111 |
| `layout/` | 10 | 94 | 103 |
| `assets/` (scss + svg) | 8 | 91 | 93 |
| Raiz do projeto (`index.html`, `.env.*`, `package.json`) | 10 | 57 | 77 |
| `plugins/` | 6 | 51 | 60 |
| `router/` (`meta.title`) | 1 | 30 | 46 |
| `store/` (Pinia) | 6 | 24 | 33 |
| `directive/` | 3 | 5 | 5 |
| `vite/` (build) | 1 | 1 | 2 |

### 2.1 Top 20 arquivos por volume

| # | Arquivo | Linhas CJK | Ocorrências | Únicas |
|---:|---|---:|---:|---:|
| 1 | `src/views/qs/device/index.vue` (15.980 linhas totais) | 3.055 | 3.468 | 1.719 |
| 2 | `src/types/api/qs/gb28181.ts` | 131 | 355 | 186 |
| 3 | `src/views/components/common/VideoTimeLine/index.vue` | 177 | 207 | 159 |
| 4 | `src/views/qs/dashboard/index.vue` | 180 | 189 | 127 |
| 5 | `src/views/qs/map/index.vue` | 174 | 186 | 137 |
| 6 | `src/views/tool/build/RightPanel.vue` | 183 | 185 | 160 |
| 7 | `src/views/system/user/index.vue` | 141 | 164 | 131 |
| 8 | `src/components/Crontab/result.vue` | 77 | 139 | 98 |
| 9 | `src/views/zlm/cloudRecord/index.vue` | 119 | 135 | 99 |
| 10 | `src/views/qs/platform/index.vue` | 116 | 131 | 98 |
| 11 | `src/views/qs/alarm/index.vue` | 122 | 129 | 69 |
| 12 | `src/views/system/role/index.vue` | 113 | 128 | 97 |
| 13 | `src/api/qs/gb28181.ts` | 92 | 125 | 75 |
| 14 | `src/types/api/qs/device.ts` | 64 | 118 | 95 |
| 15 | `src/types/api/qs/dahua.ts` | 108 | 117 | 112 |
| 16 | `src/views/zlm/recordPlan/index.vue` | 93 | 108 | 90 |
| 17 | `src/views/system/menu/index.vue` | 92 | 107 | 93 |
| 18 | `src/views/zlm/recordPlayback/CloudRecordPlayback.vue` | 90 | 104 | 86 |
| 19 | `src/views/zlm/deviceRecordPlayback/CloudRecordPlayback.vue` | 84 | 99 | 81 |
| 20 | `src/views/zlm/mediaServer/addMediaServer.vue` | 72 | 93 | 62 |

`src/views/qs/device/index.vue` concentra **32% de todo o CJK do frontend**. É um arquivo
monolítico de 15.980 linhas com a tela de dispositivos + modais de todos os protocolos.

### 2.2 Strings mais frequentes (top 25)

| Ocorr. | CJK | Leitura |
|---:|---|---|
| 211 | 设备 | dispositivo |
| 75 | 海康 | Hikvision |
| 72 | 删除 | excluir |
| 70 | 刷新 | atualizar |
| 69 | 地址 | endereço |
| 66 | 关闭 | fechar |
| 62 | 状态 | status |
| 58 | 不能为空 | não pode ficar vazio |
| 47 | 获取 | obter |
| 47 | 国标 | padrão nacional (GB28181) |
| 46 | 请输入 | digite |
| 39 | 通道 | canal |
| 39 | 王林 | (nome próprio — dado de exemplo) |
| 37 | 设备手机号不能为空 | telefone do dispositivo é obrigatório |
| 36 | 重置 | redefinir |
| 35 | 搜索 | buscar |
| 35 | 创建时间 | data de criação |
| 34 | 删除成功 | excluído com sucesso |
| 33 | 消息体 | corpo da mensagem |
| 33 | 编号 | código/ID |
| 33 | 设备名称 | nome do dispositivo |
| 32 | 修改 | editar |
| 32 | 端口 | porta |
| 29 | 操作 | ações |
| 28 | 取消 | cancelar |

---

## 3. Verificação das armadilhas conhecidas

### ✅ CONFIRMADA — #1: texto visível vem do MySQL

Evidência: `sql/ry-cloud.sql` tem **96 linhas** `INSERT INTO sys_menu` com CJK, **46** em
`sys_dict_data`, **17** em `sys_dict_type`, 10 em `sys_dept`, 8 em `sys_config`, 4 em
`sys_post`, 2 em `sys_role`, 1 em `sys_notice`. O frontend monta o menu lateral a partir da API
(`src/api/menu.ts` → `/system/menu/getRouters`), portanto traduzir só os `.vue` deixaria o menu
inteiro em chinês. Detalhamento na seção 4.

### ✅ CONFIRMADA — #2: mensagens do backend vazam para a UI

Evidência (contagem de linhas com CJK que casam com o padrão):

| Padrão | Linhas | Arquivos | Chega ao usuário? |
|---|---:|---:|---|
| `AjaxResult.error/success` · `R.fail/ok` | 414 | 34 | **Sim** — vira toast |
| `throw new ServiceException/Exception(...)` | 507 | 47 | **Sim** — capturado pelo `GlobalExceptionHandler` e devolvido em `msg` |
| `@NotNull/@NotBlank/@Size/@Pattern/@Email(message=...)` | 88 | 24 | **Sim** — erro de validação 400 |
| `@Excel(name = ...)` | 106 | 13 | **Sim** — cabeçalho das planilhas exportadas |
| `@Tag/@Operation/@Schema` (Swagger) | 255 | 16 | Só no Swagger UI (voltado a dev) |
| `log.info/warn/error` | 2.708 | 174 | **Não** — só no console do servidor |

Amostras com arquivo:
- `ruoyi-auth/src/main/java/com/ruoyi/auth/service/SysLoginService.java` —
  `throw new ServiceException("用户/密码必须填写")`, `("用户密码不在指定范围")`,
  `("很遗憾，访问IP已被列入系统黑名单")`
- `ruoyi-api/ruoyi-api-dahua/.../RemoteDaHuaFallbackFactory.java` —
  `R.fail("大华sdk登录设备失败:" + throwable.getMessage())`
- `ruoyi-api/ruoyi-api-dahua/.../domain/LoginDevice.java` —
  `@NotBlank(message = "IP不能为空")`, `@NotNull(message = "端口不能为空")`
- `ruoyi-api/ruoyi-api-qs/.../domain/QsDeviceAlarm.java` —
  `@Excel(name = "告警类型", readConverterExp = "motion=移动侦测,video_loss=视频丢失,...")`

Distribuição de literais CJK por módulo (top 10 — inclui comentários e constantes internas de SDK):

| Módulo | Literais CJK |
|---|---:|
| `ruoyi-modules/ruoyi-dahua` | 9.029 |
| `ruoyi-modules/ruoyi-gb28181` | 1.138 |
| `ruoyi-modules/ruoyi-jt1078` | 943 |
| `ruoyi-modules/ruoyi-haikang` | 909 |
| `ruoyi-modules/ruoyi-haikang-isup` | 878 |
| `ruoyi-modules/ruoyi-zlm` | 755 |
| `ruoyi-modules/ruoyi-qs` | 496 |
| `ruoyi-modules/ruoyi-onvif` | 465 |
| `ruoyi-api/ruoyi-api-gb28181` | 363 |
| `ruoyi-common/ruoyi-common-core` | 317 |

O volume de `ruoyi-dahua` (9.029) é dominado por *bindings* JNA do SDK da Dahua — nomes de campo
e comentários de estrutura C, que **não** chegam à UI.

### ✅ CONFIRMADA — #3: EasyPlayer é bundle compilado

Evidência: `ruoyi-qs-nvr-ui/public/EasyPlayer/` contém 5 arquivos, todos minificados/binários:

```
EasyPlayer-pro.js     3.684.771 bytes  (minificado, sem sourcemap)
EasyPlayer-pro.wasm   2.603.116 bytes  (binário WebAssembly)
EasyPlayer-snap.wasm  3.034.592 bytes  (binário WebAssembly)
EasyPlayer-lib.js       434.948 bytes
EasyPlayer-decode.js    434.959 bytes
```

Carregado globalmente em `index.html:12` (`<script src="/EasyPlayer/EasyPlayer-pro.js">`).
Não há código-fonte no repositório e não existe pacote npm equivalente versionado no projeto.
→ Registrado em `EXCECOES-CJK.md` com as opções avaliadas.

### ✅ CONFIRMADA — #4: locale do Element Plus fixado em zh-cn

Evidência: `src/main.ts:8`
```ts
import locale from 'element-plus/es/locale/lang/zh-cn'
```
aplicado em `src/main.ts:77-82` (`app.use(ElementPlus, { locale: locale, ... })`).
Impacto: paginação (`共 X 条`, `X 条/页`), `DatePicker` (dias da semana, meses, "此刻"),
`ElMessageBox` (botões OK/Cancelar), mensagens de validação do `el-form`, `el-table` vazio
(`暂无数据`), `el-select` (`无匹配数据`), `el-transfer`, `el-upload`.

Complemento: o projeto **não usa dayjs diretamente** — usa `moment` 2.30.1 e
`moment-duration-format` (`package.json:35-36`). Element Plus traz dayjs internamente. Logo há
**duas** bibliotecas de data para localizar.

### ✅ CONFIRMADA — #5: strings hardcoded fora de templates `.vue`

Evidência:
- `src/router/index.ts` — **13** ocorrências de `title: '<CJK>'` em `meta`, ex. linha 69
  `meta: { title: '首页', icon: 'dashboard', affix: true }`, linha 77 `title: '锁定屏幕'`,
  linha 106 `title: '大屏监控'`, linha 124 `title: '分配角色'`, linha 152 `title: '字典数据'`.
- `src/utils/errorCode.ts` — dicionário de mensagens HTTP (401/403/404/default) em chinês.
- `src/utils/request.ts` — mensagens do interceptor axios (timeout, erro de rede, sessão expirada).
- `src/utils/validate.ts`, `src/utils/ruoyi.ts`, `src/utils/dict.ts`, `src/utils/theme.ts`,
  `src/utils/dynamicTitle.ts`, `src/utils/jsencrypt.ts`, `src/utils/permission.ts`,
  `src/utils/echarts-theme.ts` — todos com CJK (16 arquivos em `src/utils/`).
- `src/utils/generator/*.js` (5 arquivos) — gerador de formulários do RuoYi, com labels e
  templates de código contendo CJK.
- ECharts: `src/views/components/home/left-top.vue`, `left-bottom.vue`, `right-bottom.vue`,
  `top-center.vue`, `src/views/tool/build/RightPanel.vue` — legendas, `title.text`, `tooltip`,
  `series.name` em chinês.
- `index.html:2` — `<html lang="zh-CN">`.
- `index.html:213-215` — texto de loading hardcoded: `正在加载系统资源` /
  `请耐心等待，初次加载可能需要一些时间`.
- `.env.development:2` / `.env.production:2` — `VITE_APP_TITLE = ruoyi-qs-nvr` (não é CJK, mas é
  o título do produto exibido na sidebar, no login e no `document.title` — precisa mudar).
  Comentários dos `.env` estão em chinês (`# 页面标题`, `# 泉视视频监控系统/开发环境`).
- `src/settings.ts:5` e `src/utils/dynamicTitle.ts:10-12` — montagem do `document.title`.
- `package.json:4` — `"description": "泉视视频监控系统"`.
- `src/store/`, `src/plugins/`, `src/directive/`, `src/assets/**/*.scss` — volumes menores.

### ✅ CONFIRMADA — #6: comentários em chinês em massa

Ver seção 2 — as categorias `types/` (1.220 ocorrências) e `api/` (676) são quase inteiramente
JSDoc/comentário. Decisão de escopo registrada no `DECISION-LOG.md` (D-004).

### ⚠️ ACHADO ADICIONAL (não previsto) — #7: assets binários com CJK

9 arquivos de imagem/fonte contêm CJK embutido:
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
Não editáveis por texto. Registrados em `EXCECOES-CJK.md`.

### ⚠️ ACHADO ADICIONAL (não previsto) — #8: dependência de serviço de mapa chinês

`index.html:14`:
```html
<script src="http://api.tianditu.gov.cn/api?v=4.0&tk=45bcf1e117a1e74f6b0815dc881ced18"></script>
```
Tianditu (天地图) é o serviço de mapas oficial do governo chinês, com **token embutido no
repositório**, carregado por **HTTP puro** em toda página. Cobertura de ruas no Brasil é
inexistente. `src/views/qs/map/index.vue` (186 ocorrências CJK) é a tela de mapa.
→ Risco de produção. Registrado no `DECISION-LOG.md` (D-010) e no relatório final.

### ✅ REFUTADA — não existe nenhuma estrutura de i18n

- Frontend: `grep -rn "vue-i18n\|useI18n\|\$t(" src/ package.json` → **zero** ocorrências em
  arquivos de texto (o único match é falso positivo binário em `login-background.jpg`).
  `package.json` não lista `vue-i18n`.
- Backend: `find . -name "messages*.properties" -o -name "*i18n*"` (excluindo `target/` e
  `.git/`) → **zero** arquivos. Não há `MessageSource`, não há `messages.properties`.
  `com.ruoyi.common.core.utils.MessageUtils` existe no RuoYi original mas **não** está presente
  aqui — confirmado: nenhum arquivo de bundle.

→ Consequência: qualquer abordagem de i18n formal (Opção B) exige **criar** a infraestrutura
do zero em ambos os lados. Ver Fase 2.

---

## 4. Banco de dados — tabelas e colunas com texto exibível

Fonte: `sql/ry-cloud.sql` (dump Navicat de MySQL 5.7.44 — cabeçalho linhas 1-14).
44 tabelas no total. Abaixo, as que têm texto que chega à tela.

### 4.1 Tabelas de sistema (seed obrigatório)

| Tabela | Colunas exibíveis | Linhas `INSERT` com CJK | Onde aparece na UI |
|---|---|---:|---|
| `sys_menu` | `menu_name`, `remark` | 96 | **Menu lateral, breadcrumb, tags-view, tela Menus** |
| `sys_dict_data` | `dict_label`, `remark` | 46 | Todos os `<el-select>`/`DictTag` do sistema |
| `sys_dict_type` | `dict_name`, `remark` | 17 | Tela Dicionários |
| `sys_dept` | `dept_name` | 10 | Árvore de departamentos, filtro de usuários |
| `sys_config` | `config_name`, `config_value`, `remark` | 8 | Tela Parâmetros |
| `sys_post` | `post_name`, `remark` | 4 | Tela Cargos, modal de usuário |
| `sys_role` | `role_name`, `remark` | 2 | Tela Perfis, atribuição de perfil |
| `sys_notice` | `notice_title`, `notice_content` | 1 | Avisos (navbar + tela) |
| `sys_user` | `nick_name`, `remark` | 2 | Usuário `admin`/`ry` — nomes próprios chineses |
| `sys_job` | `job_name`, `remark` | 9 | Tela Tarefas agendadas |

### 4.2 Tabelas de domínio NVR

| Tabela | Colunas exibíveis | Linhas `INSERT` com CJK | Observação |
|---|---|---:|---|
| `qs_common_region` | `name` | 2 | Árvore de regiões (área administrativa) |
| `qs_common_group` | `name` | 2 | Árvore de grupos de negócio |
| `qs_device` | `device_name`, `user_name`, `onvif_host_name`, `remark` | 3 | Dispositivos de exemplo |
| `qs_gb28181_platform` | (nome de plataforma) | 1 | Plataforma GB28181 de exemplo |
| `zlm_record_plan` | `name` | 1 | Plano de gravação de exemplo |
| `zlm_media_server` | — (nenhuma coluna de rótulo) | 0 | 1 linha, IP `192.168.31.12` |
| `qs_device_alarm` | (descrição do alarme) | 23 | Alarmes de exemplo |

### 4.3 Dados transacionais de exemplo (ruído — não é seed de produção)

| Tabela | Linhas `INSERT` com CJK | Decisão |
|---|---:|---|
| `sys_oper_log` | **1.478** | Log de operação do desenvolvedor. **Deve ser esvaziado**, não traduzido. |
| `sys_logininfor` | 98 | Log de login do desenvolvedor. Esvaziar. |
| `sys_job_log` | 29 | Log de tarefa. Esvaziar. |
| `gen_table` / `gen_table_column` | 3 / 20 | Metadados do gerador de código. Esvaziar. |

`sys_oper_log` sozinho é **59% de todo o CJK do arquivo SQL** e é puro lixo de
desenvolvimento (inclui nomes próprios reais, ex. `王林`, 39 ocorrências).

### 4.4 Comentários de DDL

630 linhas com CJK em `COMMENT '...'` de `CREATE TABLE` (nomes de coluna/tabela). Não são
exibidos na UI do produto — só aparecem em ferramentas de banco e na tela do gerador de código
do RuoYi (`views/tool/gen`). Decisão em `DECISION-LOG.md` (D-005).

### 4.5 Configuração Nacos (`sql/ry-config.sql`)

- 34 linhas `INSERT INTO config_info` com CJK + 13 em `his_config_info` (histórico — descartável).
- Conteúdo: 16 arquivos de configuração (`application-dev.yml`, `ruoyi-<módulo>-dev.yml`).
- O CJK aqui é **comentário de YAML** (`# 端口范围`, etc.), não texto de UI.
- **Relevante para a Fase 5 (não para tradução):** contém IPs fixos
  `192.168.1.200` e `192.168.31.12` em `hook-ip`/`ip`, `jdbc:mysql://localhost:3306/ry-cloud`,
  Redis em `127.0.0.1:6379`, secret do ZLM `hxkj_zlm`, MinIO `secretKey: minioadmin`.

---

## 5. Backend — pontos de vazamento para a UI (escopo de tradução)

Escopo recomendado (**1.238 linhas**), em ordem de prioridade:

| # | Alvo | Linhas | Arquivos-chave |
|---|---|---:|---|
| B1 | `throw new ServiceException(...)` | 507 | `ruoyi-auth/.../SysLoginService.java`, `ruoyi-modules/ruoyi-system/.../service/impl/*` |
| B2 | `AjaxResult.error(...)` / `R.fail(...)` | 414 | `ruoyi-api/*/factory/Remote*FallbackFactory.java`, controllers de `ruoyi-modules/*` |
| B3 | `@Excel(name=...)` + `readConverterExp` | 106 | `ruoyi-api/ruoyi-api-qs/.../QsDeviceAlarm.java`, `ruoyi-api-system/.../SysUser.java` etc. |
| B4 | Anotações de validação (`message=`) | 88 | `ruoyi-api/ruoyi-api-{dahua,haikang}/.../LoginDevice.java`, DTOs de `ruoyi-api-qs` |

| B5 | `@Log(title=...)` | 123 | controllers de `ruoyi-modules/*` e `ruoyi-visual` |

> **B5 foi acrescentado durante a execução.** O escopo inicial (B1–B4) não previa `@Log`, mas essa
> anotação alimenta `sys_oper_log.title`, que é exibido na coluna "Módulo" da tela **Log de
> operações**. São 123 anotações — texto que o usuário lê. Verificado e traduzido.

Fora de escopo (justificado em `EXCECOES-CJK.md`):
- 2.708 linhas de `log.*` — console do servidor, não a UI.
- 255 linhas de anotação Swagger — documentação para desenvolvedor.
- ~9.000 literais de *binding* de SDK Dahua/Hikvision — estruturas nativas; alterar quebra o SDK.

---

## 6. `[LACUNA]` — itens que não pude verificar nesta fase

- **L-01** Não é possível confirmar por leitura estática **quais** dos 507 `ServiceException`
  chegam de fato à tela (depende de qual endpoint a UI chama). A validação da Fase 5 vai cobrir
  os caminhos exercitados; os demais serão traduzidos por precaução.
- **L-02** Strings internas do EasyPlayer não são inspecionáveis sem desminificar o bundle de
  3,6 MB. Não sei se o player exibe texto CJK em erro de stream até ver um erro real.
- **L-03** Não sei se `sys_menu` contém entradas geradas dinamicamente pelo módulo `ruoyi-gen`
  em runtime (o gerador de código pode inserir menus). Se sim, código novo nasceria em chinês —
  investigar no lote de `views/tool/gen`.
- ~~**L-04** Volume de CJK nos arquivos `.xml` de MyBatis não foi medido.~~ **FECHADA:**
  10 mappers, **30 linhas** com CJK, 100% comentários XML de filtro de data
  (`<!-- 开始时间检索 -->` / `<!-- 结束时间检索 -->`), ex.
  `ruoyi-modules/ruoyi-gen/src/main/resources/mapper/generator/GenTableMapper.xml:70,73,90,93`.
  Nenhum literal exibível. Fora de escopo.
