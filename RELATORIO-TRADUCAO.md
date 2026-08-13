# RELATÓRIO — internacionalização PT-BR do ruoyi-qs-nvr

- **Data:** 2026-08-10
- **Backend:** `ruoyi-qs-nvr` · branch `feature/i18n-pt-br` · base `292e54f`
- **Frontend:** `ruoyi-qs-nvr-ui` · branch `feature/i18n-pt-br` · base `d504f25`
- **Estratégia:** substituição direta (Opção A) — justificada com medição em `DECISION-LOG.md` D-001

---

## 1. Resumo por fase

### Fase 0 — Setup
Repositórios clonados lado a lado, branch `feature/i18n-pt-br` em cada um. JDK 17 (Microsoft
OpenJDK) e Maven 3.9.9 instalados (não havia nenhum dos dois na máquina). Inventário de infra
levantado a partir de `docker/`, `pom.xml`, `sql/`, `README.zh-CN.md` e dos 15 `bootstrap.yml`:
Java 17, Spring Boot 3.5.11, Spring Cloud 2025.0.1, Spring Cloud Alibaba 2025.0.0.0, MySQL 5.7,
Redis, Nacos, ZLMediaKit; 16 serviços de aplicação em portas 8080–9300.

**Achados que mudaram o plano:** `docker/copy.sh` está quebrado (B-001), nenhum SQL cria seu
banco (B-002), e o ZLMediaKit **não existe** no `docker-compose.yml` apesar de o README listá-lo
(D-017).

### Fase 1 — Inventário
`INVENTARIO-STRINGS.md`. Frontend: **10.833 ocorrências de CJK, 4.994 strings únicas, 231
arquivos**. Backend: 16.343 literais CJK em 1.261 arquivos `.java`, dos quais **1.115 linhas
chegam à UI**. SQL: 2.485 linhas com CJK em `ry-cloud.sql` e 95 em `ry-config.sql`.

As 6 armadilhas previstas foram **todas confirmadas** com arquivo e linha. Duas não previstas
apareceram: assets binários com CJK embutido e dependência do serviço de mapas chinês Tianditu.

### Fase 2 — Glossário e estratégia
`GLOSSARIO-PTBR.md` com terminologia de CFTV brasileira (Intelbras/Hikvision BR/Dahua BR/
Digifort). Opção A recomendada e adotada — o argumento decisivo é que **não existe nenhuma base
de i18n** nos dois lados e que o banco obriga substituição direta de qualquer forma
(`DECISION-LOG.md` D-001).

### Fase 3 — Tradução
Implementada como pipeline determinístico e idempotente (D-014):
pré-passe literal → substituição de *run* CJK completo (chave mais longa primeiro) → composição
gulosa para a cauda de comentários. Dicionário de **4.398 entradas** em 15 arquivos JSON
versionados.

**Escopo do backend ampliado duas vezes durante a execução**, sempre com o sistema rodando:
**B5** (`@Log(title=...)`, 123 linhas) e depois **B6/B7** (157 linhas) — mensagens de resposta
que não passavam por `AjaxResult`/exceção e rótulos de enum serializados. Os dois casos só
apareceram ao usar o sistema, não ao ler o código. Ver `DECISION-LOG.md` D-032.

### Fase 4 — Layout
Primeira passada feita por estimativa; **estava errada em dois pontos** e foi refeita com
medição real em navegador. Detalhes na seção 4.

### Fase 5 — Serviço local e validação
Stack completa no ar e roteiro executado. Detalhes na seção 3.

---

## 2. Estatísticas

### 2.1 Volume traduzido

| Categoria | Unidade | Qtd. |
|---|---|---:|
| Frontend — ocorrências de string CJK substituídas | ocorrências | 10.833 |
| Frontend — strings únicas | strings | 4.994 |
| — das quais **visíveis ao usuário** (curadas à mão) | strings | **2.317** |
| — das quais só em comentário (composição) | strings | 2.669 |
| Frontend — arquivos alterados | arquivos | 228 |
| SQL — `INSERT` de seed traduzidos | linhas | 405 exatas + 500 compostas |
| SQL — `INSERT` de log de dev removidos | linhas | **1.635** |
| Backend — mensagens de UI traduzidas | linhas | **1.395** |
| — `throw new ServiceException(...)` | linhas | 507 |
| — `AjaxResult.error` / `R.fail` | linhas | 414 |
| — `@Excel(name, readConverterExp)` | linhas | 106 |
| — anotações de validação (`message=`) | linhas | 88 |
| — `@Log(title=...)` (coluna Módulo do log de operações) | linhas | 123 |
| — B6: corpo de resposta fora dos padrões (gateway, `BaseController`, `setMsg`, `@Xss`) | linhas | 51 |
| — B7: rótulos de enum de domínio (taxonomia GB28181, tipo de stream) | linhas | 106 |
| Backend — arquivos alterados | arquivos | 145 |
| Dicionário — entradas versionadas | pares | **4.398** |

### 2.2 Seed do banco por tabela

| Tabela | Registros | Onde aparece |
|---|---:|---|
| `sys_menu` | 96 | menu lateral, breadcrumb, tags-view |
| `sys_dict_data` | 56 | todos os `<el-select>` e `DictTag` |
| `sys_dict_type` | 17 | tela Dicionários |
| `sys_dept` | 10 | árvore de departamentos |
| `sys_config` | 8 | tela Parâmetros |
| `sys_post` | 4 | tela Cargos |
| `sys_role` | 2 | tela Perfis |
| `sys_notice` | 1 | avisos (conteúdo estava em blob hexadecimal) |
| `qs_common_region` / `qs_common_group` | 2 / 2 | árvores de região e grupo |

### 2.3 Commits

Frontend (6):
```
80a6c21 ui: fix pt-BR layout regressions found by measuring in the browser
0c146da ui: adapt layout to longer pt-BR strings
8c769f0 i18n: translate system views, shared components and API layer to pt-BR
f55aaae i18n: translate NVR domain views to pt-BR
2c3ed51 i18n: translate app shell to pt-BR (layout, router, utils, title)
d7e898e i18n: switch Element Plus and moment locale to pt-BR
```
Backend (4):
```
0a060c3 i18n: translate response messages and domain enum labels (B6, B7)
a322ed2 i18n: translate @Log(title) so the operation log shows pt-BR modules
83335d2 i18n: translate backend messages that surface in the UI to pt-BR
46364d2 i18n: translate SQL seed to pt-BR and drop dev transactional logs
```

Documentos e ferramental ficam na raiz do workspace (não versionados nos dois repositórios):
`INVENTARIO-STRINGS.md`, `GLOSSARIO-PTBR.md`, `DECISION-LOG.md`, `EXCECOES-CJK.md`,
`BUGS-ENCONTRADOS.md`, `RELATORIO-TRADUCAO.md`, `COMO-RODAR.md`, `i18n/` (dicionário + 6 scripts)
e `infra/` (compose + init do MySQL + scripts de apoio).

---

## 3. Critérios de aceite

| Critério | Status | Evidência |
|---|---|---|
| `grep -rP '[\x{4e00}-\x{9fff}]' src/` = zero em código de UI | ✅ | 0 arquivos (só os 9 binários, em `EXCECOES-CJK.md`) |
| SQL de seed sem CJK nas colunas exibíveis | ✅ | `grep -c` = **0** nos 3 arquivos de `sql/` |
| `npm run build` conclui sem erros | ✅ | `✓ built in 3m 45s`, 2.784 módulos |
| Backend compila | ✅ | `mvn -DskipTests clean package` exit **0**, **38 jars** |
| Backend sobe sem erros | ✅ | 5/5 módulos com `Started ...Application` |
| Roteiro da Fase 5 passa | ✅ (com 1 lacuna) | abaixo |
| Sem quebra visual grosseira | ✅ | medição em 24 rotas, seção 4 |
| 4 documentos entregues | ✅ | + `BUGS-ENCONTRADOS.md` e `RELATORIO-TRADUCAO.md` |

### 3.1 Roteiro de validação executado

Ambiente: `infra/docker-compose.yml` (MySQL 5.7, Redis 7, Nacos 2.4.3, ZLMediaKit master,
gateway, auth, system, qs, zlm) + `npm run dev` em `http://localhost`.

| # | Teste | Resultado |
|---|---|---|
| 1 | Login sem código | `{"code":500,"msg":"O código é obrigatório"}` ✅ |
| 2 | Endpoint do captcha | `{"msg":"Operação realizada", ...}` ✅ |
| 3 | Login com senha incorreta | `{"msg":"Usuário não encontrado/Senha incorreta"}` ✅ |
| 4 | Login correto (`admin`/`admin123`) | token JWT emitido ✅ |
| 5 | Tela de login | "QS NVR", "Conta", "Senha", "Código", "Lembrar senha", "Entrar" ✅ |
| 6 | Menu lateral via `/system/menu/getRouters` | **35 itens, 100% PT-BR** ✅ (prova de que o SQL traduzido foi aplicado) |
| 7 | Breadcrumb e tags-view | "Início / Sistema / Usuários" ✅ |
| 8 | Cabeçalhos de tabela | Código, Usuário, Nome de exibição, Departamento, Telefone, Status, Criado em, Ações ✅ |
| 9 | Árvore de departamentos (seed) | QS Tecnologia, Matriz, P&D, Comercial, Qualidade, Financeiro, Operações, Filial ✅ |
| 10 | Paginação (locale Element Plus) | "Total 2", "10/página", "Ir para" ✅ |
| 11 | Modal de criação | título "Adicionar usuário", 11 rótulos, rodapé "Confirmar"/"Cancelar" ✅ |
| 12 | Validação de formulário | "O nome de exibição é obrigatório", "O usuário é obrigatório" ✅ |
| 13 | Navegação por 24 rotas | todas carregam; `pageOverflowX = 0` em todas ✅ |
| 14 | Comentários de config no Nacos | traduzidos (ex. `# faixa de portas`) ✅ |
| 15 | Stream ao vivo / reprodução com dispositivo real | **`[LACUNA]`** — sem câmera |

**`[LACUNA]` L-05:** validação com stream real pendente. Não há dispositivo RTSP/ONVIF nem
câmera Hikvision/Dahua neste ambiente. As telas de vídeo abrem e não apresentam corte de layout,
mas os textos internos do player EasyPlayer só aparecem diante de erro real de stream
(`EXCECOES-CJK.md` E-02).

**`[LACUNA]` L-06:** os módulos `dahua`, `haikang`, `haikang-isup`, `gb28181`, `jt1078`, `onvif`,
`gen`, `job`, `file` e `monitor` não foram subidos (D-016) — exigem `.dll`/`.so` do fabricante e
hardware. Suas mensagens foram traduzidas, mas não exercitadas em runtime.

---

## 4. Ajustes de UI — o que quebrou e como foi medido

Texto em português ocupa 1,6–2,5× o espaço do chinês. A primeira passada da Fase 4 foi feita
por **estimativa** e estava errada em dois pontos; a segunda foi feita **medindo
`scrollWidth` vs `clientWidth` em 24 rotas** num navegador real.

### 4.1 Defeitos que eu introduzi e corrigi

| # | O que fiz de errado | Como apareceu | Correção |
|---|---|---|---|
| 1 | Converti `width` → `min-width` em 61 colunas | tabela de usuários passou a pedir **925px** num container de **485px**; cabeçalho cortado | volta a largura fixa, ampliada até 175px (D-029) |
| 2 | Fórmula `min(max(needed, w), TETO)` | **encolheu** a coluna "Ações" de 280px → 175px, apertando 4 botões | `max(w, min(needed, TETO))` — nunca reduz |
| 3 | Espaço faltando entre ASCII e tradução | `IPEndereço`, `SD Cartão SD`, `SDKTipo` | pré-passe de token misto + regra de espaçamento; frontend reprocessado do zero (D-031) |
| 4 | Rótulo vazio no export | `readConverterExp` virou `medium=` (o glossário mapeia `中` → vazio) | pré-passe do literal inteiro (B-010) |

### 4.2 Defeitos do produto que a tradução expôs

| # | Problema | Medição | Correção |
|---|---|---|---|
| 5 | Sidebar de 200px dá só 116px ao rótulo | "Programação de gravação" precisa de 161px | sidebar → 248px (D-028) |
| 6 | `min-width: 248px !important` nos itens de submenu | item + padding = 264px numa sidebar de 248px → 16px de vazamento por item | `min-width: 0` sob `#app` |
| 7 | `splitpanes` ignora `size="16"/"84"` | panes renderizam **507px/507px** num container de 1020px | teto de 300px na árvore (D-030, B-012) |

### 4.2b Segunda rodada — defeitos que só apareceram com o sistema em uso

O usuário reportou, com captura de tela, que a barra de busca continuava quebrada. Estava:
o rótulo em duas linhas dentro de uma coluna de 108px, colidindo com o campo e com os botões.

| # | Problema | Correção |
|---|---|---|
| 8 | Minha regra `white-space: normal` quebrava rótulo de formulário **inline** em 2 linhas | rótulo acima do campo em `.el-form--inline`; a quebra fica só para formulário em coluna (D-034) |
| 9 | 14 strings mantinham ordem chinesa por causa de ASCII intercalado (`"Digite cron Expressão cron"`, `"Servidor500Falha"`, `Confirma "X""Y"esta tarefa?`) | `i18n/polir-ptbr.py` (D-035) |
| 10 | Minha auditoria mediu páginas 404: usei `/qs/device` quando a rota real é `/device` | rotas extraídas do menu renderizado + carga limpa por tela (D-036) |

### 4.3 Resultado medido

| Métrica | Antes | Depois |
|---|---:|---:|
| Elementos com texto cortado em `/system/dept` | 11 | **2** (8px e 4px) |
| Overflow horizontal de página (24 rotas) | 0 | **0** |
| Largura útil da tabela em `/system/user` @1280 | 485px | **692px** |
| Rótulos de menu cortados | 6 | **0** |
| Overflow dentro do modal de usuário | — | **0** |
| Rótulos de busca em 2 linhas (`/device`, `/alarm`, `/system/dict`, `/mediaServer`, `/system/user`) | vários | **0** |
| Sobreposições rótulo × campo | vários | **0** |
| Strings com ordem chinesa remanescente na UI | 14 | **0** |

Também aplicados: stack de fontes latina (o original priorizava PingFang SC / Hiragino Sans GB /
Microsoft YaHei), 63 `label-width` ampliados, 58 larguras de coluna ampliadas, 140
`show-overflow-tooltip`, e quebra de linha em toolbar, cabeçalho de tabela, rodapé de diálogo,
paginação e breadcrumb.

---

## 4.4 Dispositivos reais — integração validada em campo

Depois da tradução, o escopo foi ampliado: cadastrar os equipamentos do cliente e fazer as
funcionalidades de dispositivo funcionarem. Isso exigiu subir os módulos de SDK, que o D-016
havia deixado de fora.

### Equipamentos e o que foi lido deles

| Dispositivo | Endereço | Modelo lido do equipamento | Canais |
|---|---|---|---:|
| NVR Hikvision | 172.25.253.100 · serviço 7730 · RTSP 7732 | DS-7616NXI-K1 | 16 |
| Câmera Hikvision | 172.25.253.108 · serviço 8000 · RTSP 554 | iDS-2CD7A46G0/P-IZHS | 1 |
| Intelbras/Dahua | 172.25.0.28 · serviço 37777 · RTSP 37755 | serial 13IJ4900948AF | 18 |

### Streaming comprovado

Os três equipamentos entregam vídeo real através do ZLMediaKit:

| Stream | Resolução | FPS | Codec | Áudio |
|---|---|---:|---|---|
| NVR Hikvision D1 | 1280×720 | 12 | H264 | sim |
| Câmera Hikvision | 1280×720 | 15 | H264 | sim |
| Intelbras/Dahua D1 | 1280×720 | 10 | H265 | sim |

Também validados por SDK: informações do dispositivo, hora, armazenamento (disco de 476 GB no
NVR), lista de canais e **snapshot** (câmera, Dahua e NVR no canal 33).

### Cinco defeitos que só apareceram com equipamento real

| ID | Defeito | Como foi encontrado |
|---|---|---|
| B-015 | URL RTSP sem percent-encoding de usuário/senha | senha do cliente termina em `@` → URL saía com dois `@` e nenhum consumidor conectava |
| B-016 | Canal 1 não funciona em NVR Hikvision | snapshot: canais 1 e 2 falham, **33 e 34** funcionam |
| B-017 | `cameraCount` reporta 64 canais com 57 "online" num NVR de 16 | resposta do `getHaiKangCameraInfo` |
| B-018 | Porta RTSP fixada em 554 no código, sem campo no cadastro | RTSP dos gravadores está em 7732 e 37755 |
| B-019 | Mesmo campo `channel` para duas numerações incompatíveis | SDK exige 33 para D1; RTSP exige `/101` |

Mais dois erros de infraestrutura **meus**, registrados porque são armadilhas genéricas:
**B-020** (`command` como string no Compose trunca argumentos no `&`, descartando os `--media.*`
em silêncio) e o bind mount de jar isolado, que fazia o container seguir com o jar antigo após
`mvn package` (D-042).

### Tradução ampliada em consequência

Com os módulos de SDK no ar, apareceu CJK que nenhum arquivo `.vue` explicava: os SDKs **geram
rótulos em Java** e os devolvem no JSON (`cameraType: "本地"`, `statusDesc: "正常"`). Daí os
grupos **B8** (476 linhas, restrito a service/controller/callback, sem tocar os bindings JNA) e a
extensão ao módulo `zlm` (B-021), mais ~200 rótulos de alarme, analítico e tipo de veículo com
vocabulário de CFTV brasileiro (`dic-14`, `dic-15`).

---

## 5. Lacunas restantes e plano

| ID | Lacuna | Plano sugerido | Esforço |
|---|---|---|---|
| L-02 | Strings internas do EasyPlayer não inspecionáveis | provocar erro de stream real e fotografar; se houver CJK, avaliar troca de player | 1 dia p/ diagnóstico |
| L-05 | Sem validação com stream real | conectar uma câmera RTSP/ONVIF e rodar ao vivo, mosaico, PTZ, snapshot, reprodução | 1 dia |
| L-06 | 10 módulos não exercitados | subir com SDK e hardware do fabricante; revisar toasts | 2–3 dias |
| L-07 | Comentários traduzidos por composição (2.083 runs) | revisão humana por arquivo, ou ignorar (não é texto de produto) | opcional |
| L-08 | 9 assets binários com texto/marca chinesa | substituir por identidade visual brasileira (`logo.png` e `login-background.jpg` são prioritários) | design |
| ~~L-09~~ | ~~`@Log(title=...)` em chinês~~ | **FECHADA durante a execução:** confirmei 123 anotações em chinês e traduzi como grupo B5 (`@Log`), zerando o CJK. A coluna "Módulo" do Log de operações passa a gravar em PT-BR. | feito |

> **Nota sobre a L-09:** a coluna `sys_oper_log.title` é preenchida em runtime a partir de
> `@Log(title = ...)` nos controllers. Verifiquei: eram **123 anotações em chinês**, fora dos
> grupos B1–B4 do escopo original. Como isso é texto que o usuário lê na tela "Log de operações",
> ampliei o escopo do backend com o grupo **B5** e traduzi as 123. Verificação:
> `grep -c` de CJK em `@Log(title=...)` = **0**.

---

## 6. Riscos para produção

### 6.1 P0 — Licença de terceiros

O `README.zh-CN.md` avisa, na seção de licença, que o projeto usa código de terceiros que deve
ser substituído ou removido para uso comercial, e que a responsabilidade legal é de quem usa.
Componentes de terceiros identificados:

| Componente | Origem | Situação | Ação |
|---|---|---|---|
| **EasyPlayer** (`EasyPlayer-pro.js` + 2 `.wasm`, 10,2 MB) | TSINGSEE / tsingsee.com | **produto comercial**, sem licença no repositório, sem código-fonte, sem pacote npm | **bloqueio**: licenciar com a TSINGSEE ou trocar o player |
| **ZLMediaKit** | github.com/ZLMediaKit | MIT — compatível | manter o aviso de copyright |
| **WVP-GB28181-PRO** | gitee.com/pan648540858 | código de cascateamento GB28181 reaproveitado; verificar licença do original | auditoria jurídica |
| **JT808-Server** | gitee.com/yezhihao | base do JT808/JT1078; verificar licença | auditoria jurídica |
| **RuoYi-Cloud** | doc.ruoyi.vip | MIT | manter o aviso |
| **SDK Hikvision / Dahua** | fabricantes | EULA proprietário; redistribuir `.dll`/`.so` normalmente exige acordo | acordo com o fabricante |
| **iconfont** (`iconfont.woff2`, project 1291092) | iconfont.cn | conta de terceiro; ícones podem ter licença própria | substituir por fonte própria |

Note também que o rodapé permanece `Copyright © 2018-2026 RuoYi. All Rights Reserved.` — é
correto manter o crédito MIT, mas o produto precisa do próprio aviso ao lado.

### 6.2 P0 — Serviço de mapas chinês

`index.html:14` carrega `http://api.tianditu.gov.cn/api?v=4.0&tk=<token>` — mapas do governo
chinês, via **HTTP puro** (bloqueado como mixed content sob HTTPS), com token de terceiro
**versionado no repositório**, e sem cobertura de arruamento no Brasil. Inviável em produção
brasileira. Trocar por Leaflet + OpenStreetMap ou Google Maps JS API significa reescrever
`src/views/qs/map/index.vue` (D-010, B-004).

### 6.3 P1 — Credenciais e segredos no repositório

- Nacos semeia senha do MySQL `haoxin` e do Redis `123456` dentro de `ry-config.sql` (B-011).
- Senha inicial de usuário `123456` em `sys_config`.
- Secret do ZLM `hxkj_zlm` fixo no seed (B-005).
- `minioadmin` como secretKey do MinIO no config do Nacos.
- Token do Tianditu no HTML.
- `nacos.core.auth.enabled=false` e a chave de token padrão em `docker/nacos/conf/application.properties`.

Tudo isso precisa virar variável de ambiente/secret antes de qualquer exposição.

### 6.4 P1 — MySQL 5.7 fora de suporte

Os dumps são 5.7.44 e o compose usa `mysql:5.7`, cujo suporte terminou em **outubro de 2023**
(o README anuncia 8.0 — B-008). Migrar para 8.0 exige revisar `utf8_bin`, `bigint(20)` e
`ONLY_FULL_GROUP_BY`.

### 6.5 P1 — LGPD no dump distribuído

O dump original vinha com 1.635 registros de log do desenvolvedor, incluindo nome próprio real
(`王林`, 39 vezes), IPs e user-agents (B-003). Removidos aqui, mas é sinal de que o processo de
release não sanitiza dados — vale um passo automatizado antes de empacotar.

### 6.6 P2 — Ambiente Docker publicado não funciona como documentado

`copy.sh` com caminhos inexistentes (B-001), SQL sem `CREATE DATABASE` (B-002), credenciais
divergentes (B-011), `docker-compose.yml` sobrescrevendo a tag oficial `mysql:5.7` (B-006) e
ausência do ZLMediaKit (D-017). Quem seguir o README não sobe o sistema.

### 6.7 P2 — Anotação `@Log(title=...)` em chinês

Ver L-09. Afeta a tela de Log de operações a partir de agora.

---

## 7. Próximos passos recomendados

1. **Decidir o EasyPlayer** — é o único bloqueio jurídico duro. Licenciar ou trocar.
3. **Trocar o provedor de mapa** — projeto próprio, ~1 semana com os recursos atuais da tela.
4. **Extrair segredos para variáveis de ambiente** e regerar o `ry-config.sql` sem senhas.
5. **Migrar para MySQL 8.0** e atualizar os dumps.
6. **Substituir os 9 assets binários** pela identidade visual do produto.
7. **Validar com hardware real** — uma câmera RTSP e uma Hikvision cobrem a maior parte das
   telas de vídeo.
8. **Consertar o ambiente Docker** (B-001, B-002, B-006, B-011) para que o README seja executável.
9. Se multi-idioma entrar no roadmap, os 15 arquivos de `i18n/dicionario-*.json` já são o
   mapeamento zh-CN → pt-BR completo, pronto para virar `zh-CN.js` + `pt-BR.js` (D-001).

---

## 8. Como reproduzir e como rodar

### Reproduzir a tradução do zero
```bash
bash i18n/refazer-frontend.sh                      # frontend: restaura, traduz, ajusta layout
python i18n/preparar-sql.py                        # SQL: remove logs de dev, normaliza usuários
python i18n/aplicar-traducao.py --alvo sql         # SQL: traduz
python i18n/traduzir-backend.py                    # backend: mensagens B1-B4
```

### Subir o ambiente local
```bash
cd ruoyi-qs-nvr && mvn -DskipTests clean package   # JDK 17
python infra/gerar-init.py
docker compose -f infra/docker-compose.yml up -d
cd ruoyi-qs-nvr-ui && npm install && npm run dev
```
Acesso: `http://localhost` · `admin` / `admin123`

Nota de ambiente: os módulos Java rodam em container porque nesta máquina Windows o JDK 17 não
consegue abrir o `Selector` (AF_UNIX bloqueado) — diagnóstico completo em `DECISION-LOG.md`
D-026. Em Linux ou em outra máquina Windows, `java -jar` no host funciona normalmente.

### Verificar o critério de aceite
```bash
cd ruoyi-qs-nvr-ui && LC_ALL=C.UTF-8 grep -rlP '[\x{4e00}-\x{9fff}]' src/ | grep -vE '\.(png|jpg|jpeg|gif|woff2|woff|ttf|ico)$'
```
