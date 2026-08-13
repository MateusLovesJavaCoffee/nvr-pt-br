# GLOSSÁRIO PT-BR — ruoyi-qs-nvr

Mapeamento **chinês → português brasileiro** para o VMS/NVR. Referências de estilo: Intelbras
(Defense IA / SIM Next), Hikvision Brasil (iVMS/HikCentral), Dahua Brasil (SmartPSS/DSS),
Digifort.

**Este glossário é lei.** Nenhuma tradução no código pode contrariá-lo. Divergência exige
alteração deste arquivo + registro no `DECISION-LOG.md`.

## Princípios

1. **Terminologia de mercado, não tradução literal.** 云台 é "PTZ", nunca "plataforma de nuvem".
2. **Termos técnicos consagrados ficam em inglês:** stream, preset, PTZ, bitrate, ONVIF, RTSP,
   RTMP, HLS, FLV, NVR, DVR, SDK, IP, MAC, GB28181, JT808, JT1078, ISUP, timeline, hook, token,
   webhook, proxy, GPS.
3. **Botões: imperativo curto, sem artigo.** "Salvar", "Excluir", "Buscar", "Exportar".
4. **Placeholders: sem "por favor".** 请输入 → "Digite…", 请选择 → "Selecione…".
5. **Mensagens de erro: 3ª pessoa impessoal.** 播放失败 → "Falha ao reproduzir" (não
   "Não conseguimos reproduzir").
6. **Datas `DD/MM/AAAA HH:mm:ss`**; decimal com vírgula quando for número apresentado ao usuário.
7. **Gênero:** preferir formas neutras quando o objeto é ambíguo ("Excluído com sucesso" quando o
   sujeito é o registro; "Excluída" só quando o substantivo é explicitamente feminino na frase).
8. **Capitalização:** apenas a primeira letra em rótulos e botões (sentence case), exceto siglas.
   "Nome do dispositivo", não "Nome do Dispositivo".

---

## 1. Domínio de vídeo / CFTV (núcleo)

| Chinês | PT-BR | Nota |
|---|---|---|
| 预览 | **Ao vivo** | Nunca "Pré-visualização". É a tela de monitoramento em tempo real. |
| 实时预览 / 实时视频 | Ao vivo | |
| 回放 | **Reprodução** | Ação de reproduzir gravação. |
| 录像回放 | Reprodução de gravações | |
| 录像 | **Gravação** | Substantivo. `录像中` → "Gravando". `未录像` → "Sem gravação". |
| 录像计划 | Programação de gravação | Intelbras usa "Programação". |
| 云端录像 / 云录像 | Gravação em nuvem | |
| 云台 | **PTZ** | Jamais traduzir. |
| 云台控制 | Controle PTZ | |
| 预置点 / 预置位 | **Preset** | Termo consagrado; masculino ("o preset"). |
| 巡航 | **Tour** | "Ronda" é aceitável para rondas de guarda humanas — aqui é o tour PTZ. |
| 轮巡 / 轮播 | Ciclo automático | Alternância automática de câmeras no mosaico. |
| 变倍 | **Zoom** | |
| 聚焦 / 调焦 | **Foco** | |
| 光圈 | **Íris** | Termo de ótica usado pelos fabricantes BR. |
| 分屏 | **Mosaico** | `4分屏` → "Mosaico 4". |
| 屏 (sufixo de layout) | (usar "Mosaico N") | `9屏` → "Mosaico 9". |
| 全屏 | Tela cheia | |
| 退出全屏 | Sair da tela cheia | |
| 布局 | Layout | |
| 通道 | **Canal** | |
| 通道号 | Nº do canal | |
| 设备 | **Dispositivo** | Padrão do mercado para "device" genérico (câmera, NVR, encoder). |
| 摄像头 / 摄像机 | **Câmera** | Quando o texto se refere especificamente à câmera. |
| 抓图 / 截图 | **Snapshot** | Aceito "Captura" em textos corridos; botão usa "Snapshot". |
| 拍照 | Foto | Comando JT808 de foto do veículo. |
| 码流 | **Stream** | |
| 主码流 | Stream principal | |
| 辅码流 / 子码流 | Stream secundário | |
| 码流类型 | Tipo de stream | |
| 普清 / 标清 | **SD** | Rótulo curto de qualidade. |
| 高清 | **HD** | |
| 超清 | **Full HD** | O produto usa 3 níveis; "超清" é o topo. |
| 码率 | **Bitrate** | |
| 帧率 | **FPS** | |
| 分辨率 | Resolução | |
| 图像质量 | Qualidade de imagem | |
| 拉流 | Puxar stream | `拉流失败` → "Falha ao puxar o stream". |
| 推流 | Enviar stream | Dispositivo "push". |
| 推流地址 | Endereço de envio | |
| 播放地址 | Endereço de reprodução | |
| 播放 | Reproduzir | Botão. |
| 停止播放 | Parar reprodução | |
| 暂停 | Pausar | |
| 停止 | Parar | |
| 语音对讲 | **Áudio bidirecional** | Termo Intelbras/Hikvision BR. |
| 对讲 | Áudio bidirecional | |
| 时间轴 | **Timeline** | |
| 倍速 | Velocidade | `2倍速` → "2x". |
| 流媒体 | Servidor de mídia | ZLMediaKit. |
| 流媒体服务 / 媒体服务器 | Servidor de mídia | |
| 节点 | Nó | Nó do cluster de mídia. |
| 视频丢失 | Perda de vídeo | |
| 视频遮挡 | Obstrução de vídeo | Terminologia Intelbras. |
| 移动侦测 | **Detecção de movimento** | |
| 越界侦测 / 越界检测 | Cruzamento de linha | Padrão Hikvision BR. |
| 区域入侵 / 进入区域 | Intrusão em área | |
| 智能分析 | Análise inteligente | |

## 2. Alarmes e estados

| Chinês | PT-BR | Nota |
|---|---|---|
| 告警 | **Alarme** | **Padronizado como "Alarme"** em todo o sistema (não "Evento"). |
| 报警 | Alarme | Mesmo conceito, grafia alternativa no JT808. |
| 告警类型 | Tipo de alarme | |
| 告警处理 | Tratamento de alarme | |
| 布防 | **Armar** | |
| 撤防 | **Desarmar** | |
| 在线 | Online | |
| 离线 | Offline | |
| 状态 | Status | |
| 正常 | Normal | |
| 异常 | Falha | "Anormal" soa mal em PT-BR de produto; Intelbras usa "Falha". |
| 未知 | Desconhecido | |
| 启用 / 已启用 | Ativo | Estado. |
| 禁用 / 停用 | Inativo | |
| 开启 | Ativar | Ação. |
| 关闭 (ação em switch) | Desativar | |
| 关闭 (fechar janela) | Fechar | Depende do contexto — ver D-008. |
| 暂无数据 | Nenhum registro | |
| 暂无 | — (vazio / "Nenhum") | |

## 3. Protocolos e fabricantes

| Chinês | PT-BR | Nota |
|---|---|---|
| 国标 | **GB28181** | Nunca "padrão nacional". |
| 国标级联 | Cascateamento GB28181 | |
| 级联 | **Cascateamento** | |
| 上级平台 | Plataforma superior | |
| 下级平台 | Plataforma subordinada | |
| 平台 | Plataforma | |
| 目录订阅 | Assinatura de catálogo | |
| 目录推送 | Envio de catálogo | |
| 信令 | Sinalização | SIP. |
| 心跳 | Heartbeat | |
| 注册 / 注销 | Registrar / Cancelar registro | |
| 部标 | **JT808/JT1078** | "Padrão do Ministério dos Transportes" (CN) — usar a sigla. |
| 车载 | Veicular | |
| 终端 | Terminal | Terminal veicular JT808. |
| 海康 / 海康威视 | **Hikvision** | |
| 大华 | **Dahua** | |
| 宇视 | Uniview | |
| 萤石 | Ezviz | |
| 乐橙 | Imou | |
| 天地伟业 | Tiandy | |
| 泉视 | (nome do produto — ver D-002) | |
| 厂商 / 制造商 | Fabricante | |
| 型号 / 设备型号 | Modelo | |
| 固件版本 | Versão do firmware | |
| 软件版本 | Versão do software | |
| 序列号 | Nº de série | |
| 接入类型 | Tipo de conexão | Como o dispositivo entra no sistema (RTSP, ONVIF, SDK…). |
| 接入地址 | Endereço de conexão | |
| 直播流 | Stream ao vivo | |

## 4. Rede e infraestrutura

| Chinês | PT-BR |
|---|---|
| 地址 | Endereço |
| IP地址 | Endereço IP |
| 端口 | Porta |
| 端口配置 | Configuração de portas |
| 网络配置 | Configuração de rede |
| 网络状态 | Status da rede |
| 用户名 | Usuário |
| 密码 | Senha |
| 服务器 | Servidor |
| 客户端 | Cliente |
| 协议 | Protocolo |
| 协议版本 | Versão do protocolo |
| 超时 | Tempo esgotado |
| 连接 | Conexão |
| 连接测试 | Testar conexão |
| 重启 | Reiniciar |
| 使用率 | Uso |
| 总容量 | Capacidade total |
| 已用空间 | Espaço usado |
| 可用空间 | Espaço livre |
| 存储信息 | Armazenamento |
| 卡信息 | Cartão SD |
| 电源状态 | Alimentação |

## 5. Organização e localização

| Chinês | PT-BR | Nota |
|---|---|---|
| 行政区划 | **Região** | "Divisão administrativa" é burocrático. A árvore é de regiões. |
| 区域 | Área | Área desenhada no mapa (JT808) ou agrupamento genérico. |
| 业务分组 / 分组 | **Grupo** | |
| 电子地图 | **Mapa** | |
| 地图 | Mapa | |
| 落图 / 设备落图 | Posicionar no mapa | |
| 经度 | Longitude |
| 纬度 | Latitude |
| 位置 | Localização |
| 轨迹 | Trajeto | JT808. |
| 轨迹回放 | Reprodução de trajeto | |
| 路线 | Rota | |
| 热力图 | Mapa de calor | |
| 定位 | Localizar | |
| 部门 | Departamento | |
| 岗位 | Cargo | |
| 角色 | **Perfil** | RuoYi "role". Mercado BR usa "Perfil de acesso". |
| 用户 | Usuário | |
| 数据大屏 / 大屏监控 | **Painel** | Tela de TV/videowall. "Dashboard" reservado ao menu principal. |

## 6. CRUD e ações (RuoYi base)

| Chinês | PT-BR |
|---|---|
| 新增 | Novo |
| 添加 | Adicionar |
| 修改 / 编辑 | Editar |
| 删除 | Excluir |
| 查询 / 搜索 | Buscar |
| 重置 | Redefinir |
| 刷新 | Atualizar |
| 导出 | Exportar |
| 导入 | Importar |
| 下载 | Baixar |
| 上传 | Enviar |
| 保存 | Salvar |
| 提交 | Enviar |
| 确定 / 确认 | Confirmar |
| 取消 | Cancelar |
| 返回 | Voltar |
| 详情 / 查看 | Detalhes |
| 复制 | Copiar |
| 清空 | Limpar |
| 展开 / 折叠 | Expandir / Recolher |
| 全选 | Selecionar tudo |
| 操作 | Ações |
| 更多 | Mais |
| 设置 | Configurações |
| 配置 | Configuração |
| 测试 | Testar |
| 同步 | Sincronizar |
| 更新 | Atualizar |
| 列表 | Lista |
| 名称 | Nome |
| 编号 | Código |
| 类型 | Tipo |
| 备注 | Observação |
| 排序 | Ordem |
| 创建时间 | Criado em |
| 更新时间 | Atualizado em |
| 开始时间 / 起始时间 | Início |
| 结束时间 | Fim |
| 参数 | Parâmetro |
| 属性 | Propriedade |
| 信息 | Informações |
| 内容 | Conteúdo |
| 提示 | Aviso |
| 步骤 | Etapa |
| 其他 | Outros |
| 是 / 否 | Sim / Não |
| 全部 | Todos |
| 默认 | Padrão |

## 7. Mensagens padrão (frases fixas)

| Chinês | PT-BR |
|---|---|
| 请输入 | Digite |
| 请输入XX | Digite o/a XX |
| 请选择 | Selecione |
| 请选择XX | Selecione o/a XX |
| XX不能为空 | XX é obrigatório |
| 操作成功 | Operação realizada |
| 操作失败 | Falha na operação |
| 新增成功 | Cadastrado com sucesso |
| 修改成功 | Alterado com sucesso |
| 删除成功 | Excluído com sucesso |
| 保存成功 | Salvo com sucesso |
| XX成功 | XX realizado com sucesso |
| XX失败 | Falha ao XX |
| 是否确认删除 | Confirma a exclusão |
| 请先选择设备 | Selecione um dispositivo primeiro |
| 系统提示 | Aviso do sistema |
| 加载中 | Carregando |
| 暂无数据 | Nenhum registro |
| 无匹配数据 | Nenhum resultado |
| 网络异常 | Falha de rede |
| 系统接口请求超时 | Tempo de resposta do servidor esgotado |
| 登录状态已过期 | Sessão expirada |

## 8. Tempo

| Chinês | PT-BR |
|---|---|
| 年 / 月 / 日 | ano / mês / dia |
| 时 / 分 / 秒 | h / min / s |
| 小时 | hora(s) |
| 今天 | Hoje |
| 昨天 | Ontem |
| 本周 / 本月 | Esta semana / Este mês |
| 最近 | Últimos |
| 时间段 | Período |
| 选择日期时间 | Selecione data e hora |

## 9. Termos que **não** se traduzem

`RTSP` `RTMP` `HLS` `FLV` `WS-FLV` `HTTP-FLV` `WebRTC` `ONVIF` `GB28181` `JT808` `JT1078`
`ISUP` `SDK` `NVR` `DVR` `PTZ` `IP` `MAC` `SIP` `RTP` `UDP` `TCP` `FPS` `SD` `HD` `Full HD`
`bitrate` `stream` `preset` `tour` `timeline` `snapshot` `hook` `token` `webhook` `proxy` `GPS`
`Hikvision` `Dahua` `ZLMediaKit` `EasyPlayer` `Nacos` `Redis` `MySQL` `MinIO` `Cron`

## 10. Decisões de padronização (resumo)

| Ambiguidade | Escolha | Registro |
|---|---|---|
| 告警 = "Alarme" ou "Evento"? | **Alarme** | D-006 |
| 抓图 = "Snapshot" ou "Captura"? | **Snapshot** em botões; "captura" em texto corrido | D-007 |
| 关闭 = "Fechar" ou "Desativar"? | Por contexto: janela → Fechar; switch/stream → Desativar/Encerrar | D-008 |
| 角色 = "Papel" ou "Perfil"? | **Perfil** | D-009 |
| 巡航 = "Tour" ou "Ronda"? | **Tour** (PTZ) | D-006 |
| 大屏 = "Painel" ou "Dashboard"? | **Painel** na tela de videowall; "Dashboard" no item de menu principal | D-011 |
| 行政区划 = "Divisão administrativa"? | **Região** | D-006 |
