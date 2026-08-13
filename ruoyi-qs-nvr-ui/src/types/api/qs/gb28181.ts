/**
 * Dispositivo GB28181/Plataforma
 */
export interface Gb28181Device {
  /**
   * ID auto incremento do banco
   */
  id?: number;

  /**
   * Dispositivo GB28181 Código
   */
  deviceId?: string;

  /**
   * Nome
   */
  name?: string;

  /**
   * Fabricante
   */
  manufacturer?: string;

  /**
   * Modelo
   */
  model?: string;

  /**
   * Versão do firmware
   */
  firmware?: string;

  /**
   * Protocolo de transporte （UDP/TCP）
   */
  transport?: string;

  /**
   * modo de transmissão do fluxo de dados
   * UDP:transporte UDP
   * TCP-ACTIVE：TCP modo ativo
   * TCP-PASSIVE：TCP modo passivo
   */
  streamMode?: string;

  /**
   * IP
   */
  ip?: string;

  /**
   * Porta
   */
  port?: number;

  /**
   * wan Endereço
   */
  hostAddress?: string;

  /**
   * define se Online ，true para Online ，false para Offline
   */
  onLine?: boolean;

  /**
   * registra Horário
   */
  registerTime?: string;

  /**
   * centro salta Horário
   */
  keepaliveTime?: string;

  /**
   * Intervalo de heartbeat
   */
  heartBeatInterval?: number;

  /**
   * Timeout de heartbeat vez número
   */
  heartBeatCount?: number;

  /**
   * posiciona recurso Sim situação situação 。 obtém o valor:0-Não;1-Sim GPS posiciona;2-Sim BeiDou posiciona(opcional,Padrão obtém o valor para 0
   */
  positionCapability?: number;

  /**
   * Canal número
   */
  channelCount?: number;

  /**
   * Validade do registro
   */
  expires?: number;

  /**
   * Criado em
   */
  createTime?: string;

  /**
   * Atualizado em
   */
  updateTime?: string;

  /**
   * Dispositivo usa mídia id, Por padrão, null
   */
  mediaServerId?: string;

  /**
   * caractere conjunto, Sim UTF-8 e GB2312
   */
  charset?: string;

  /**
   * Assinatura de catálogo semana data ，0 significa não assinar
   */
  subscribeCycleForCatalog?: number;

  /**
   * movimento Localização do dispositivo assinatura semana data ，0 significa não assinar
   */
  subscribeCycleForMobilePosition?: number;

  /**
   * movimento Localização do dispositivo Informações envia ao servidor Intervalo,único posição:s,Valor padrão 5
   */
  mobilePositionSubmissionInterval?: number;

  /**
   * Alarme assinatura semana data ，0 significa não assinar
   */
  subscribeCycleForAlarm?: number;

  /**
   * está ativo ssrc validação ， Padrão Fechar ， Ativar pode com armamento fim texto Stream
   */
  ssrcCheck?: boolean;

  /**
   * local trata sistema de coordenadas ， item antes Sim WGS84,GCJ02
   */
  geoCoordSys?: string;

  /**
   * Senha
   */
  password?: string;

  /**
   * recebe Stream IP
   */
  sdpIp?: string;

  /**
   * SIP cruza mútuo IP（ Dispositivo acessa questão Plataforma IP）
   */
  localIp?: string;

  /**
   * define se como Canal de mensagens
   */
  asMessageChannel?: boolean;

  /**
   * Dispositivo registra evento serviço Informações
   */
  sipTransactionInfo?: any;

  /**
   * controle idioma áudio para descreve Stream processo ， libera coloca recebe e ACK depois envia Stream
   */
  broadcastPushAfterAck?: boolean;

  /**
   * serviço a que pertence Id
   */
  serverId?: string;
}

/**
 * GB28181 Canal Informações
 */
export interface Gb28181Channel {
  // ==================== banco de dados campo （gb prefixo) ====================
  /**
   * GB28181-ID auto incremento do banco
   */
  gbId?: number;

  /**
   * GB28181-Código
   */
  gbDeviceId?: string;

  /**
   * GB28181-Nome
   */
  gbName?: string;

  /**
   * GB28181-Fabricante do dispositivo
   */
  gbManufacturer?: string;

  /**
   * GB28181-Modelo
   */
  gbModel?: string;

  /**
   * GB28181-Responsável pelo dispositivo
   */
  gbOwner?: string;

  /**
   * GB28181-região administrativa
   */
  gbCivilCode?: string;

  /**
   * GB28181-zona de alarme
   */
  gbBlock?: string;

  /**
   * GB28181-Local de instalação
   */
  gbAddress?: string;

  /**
   * GB28181-tem dispositivos filhos
   */
  gbParental?: number;

  /**
   * GB28181-pai ID do nó
   */
  gbParentId?: string;

  /**
   * GB28181-modo de segurança da sinalização
   */
  gbSafetyWay?: number;

  /**
   * GB28181-Forma de registro
   */
  gbRegisterWay?: number;

  /**
   * GB28181-nº de série do certificado
   */
  gbCertNum?: string;

  /**
   * GB28181-indicador de certificado válido
   */
  gbCertifiable?: number;

  /**
   * GB28181-código de motivo inválido(obrigatório para dispositivos com certificado inválido)
   */
  gbErrCode?: number;

  /**
   * GB28181-fim da validade do certificado(obrigatório para dispositivos com certificado inválido)
   */
  gbEndTime?: string;

  /**
   * GB28181-propriedade de sigilo(obrigatório)por padrão é 0;0-não sigiloso,1-sigiloso
   */
  gbSecrecy?: number;

  /**
   * GB28181-Dispositivo/IPv4 do sistema/Endereço IPv6
   */
  gbIpAddress?: string;

  /**
   * GB28181-Dispositivo/porta do sistema
   */
  gbPort?: number;

  /**
   * GB28181-senha do dispositivo
   */
  gbPassword?: string;

  /**
   * GB28181-Status do dispositivo
   */
  gbStatus?: string;

  /**
   * GB28181-Longitude sistema de coordenadas WGS-84
   */
  gbLongitude?: number;

  /**
   * GB28181-Latitude sistema de coordenadas WGS-84
   */
  gbLatitude?: number;

  /**
   * GPS Hikvision altitude
   */
  gpsAltitude?: number;

  /**
   * GPS Velocidade
   */
  gpsSpeed?: number;

  /**
   * GPS Direção
   */
  gpsDirection?: number;

  /**
   * GPS Horário
   */
  gpsTime?: string;

  /**
   * GB28181-organização virtual a que pertence Grupo ID
   */
  gbBusinessGroupId?: string;

  /**
   * GB28181-tipo de estrutura da câmera,identifica o tipo de câmera: 1-Speed dome; 2-Mini dome; 3-Bullet fixa; 4-Bullet motorizada;5-mini dome motorizado;6-panorâmica do dispositivo multissensor/Canal combinado;7-canais divididos do dispositivo multissensor; 99-movimento Dispositivo （ não rótulo ）98-vai protocolo Dispositivo （ não rótulo ）
   */
  gbPtzType?: number;

  /**
   * -extensão do tipo de posição da câmera.1-postos interestaduais,2-órgãos públicos,3-estações e terminais,4-centro amplo local 、5-corpo educação local estabelecimento 、6-comercial centro 、7-locais religiosos,8-entorno de escolas,9-área de segurança sensível Área 、10-cruza geral seco linha 。 quando Pasta item(ns) para câmera h opcional 。
   */
  gbPositionType?: number;

  /**
   * GB28181-posição de instalação da câmera: externa ou interna.1-externa,2-interna.
   */
  gbRoomType?: number;

  /**
   * GB28181-usa caminho Propriedade
   */
  gbUseType?: number;

  /**
   * GB28181-propriedade de iluminação auxiliar da câmera.1-sem iluminação auxiliar;2-iluminação infravermelha;3-iluminação branca;4-iluminação a laser;9-Outros
   */
  gbSupplyLightType?: number;

  /**
   * GB28181-direção de vigilância da câmera(eixo óptico Direção)Propriedade 。1-leste(oeste para leste)、2-oeste(leste para oeste)、3-sul(norte para sul)、4-norte(sul para norte)、5-sudeste(de noroeste a sudeste)、6-nordeste(de sudoeste a nordeste)、7-sudoeste(de nordeste a sudoeste)、8-noroeste(de sudeste a noroeste)
   */
  gbDirectionType?: number;

  /**
   * GB28181-resoluções suportadas pela câmera,aceita vários valores
   */
  gbResolution?: string;

  /**
   * GB28181-velocidade de download(opcional),aceita vários valores
   */
  gbDownloadSpeed?: string;

  /**
   * GB28181-espaço aéreo Código capacidade,obtém o valor 0-Não;1-1 camada de realce(1 camada de realce);2-2 camada de realce(2 camada de realce);3-3 camada de realce(3 camada de realce)
   */
  gbSvcSpaceSupportMod?: number;

  /**
   * GB28181-h domínio Código capacidade,obtém o valor 0-Não;1-1 camada de realce;2-2 camada de realce;3-3 camada de realce(opcional)
   */
  gbSvcTimeSupportMode?: number;

  /**
   * 2 entra controla Salvar Gravar programação, a cada 1 posição indica a cada h antes meio h
   */
  recordPLan?: number;

  /**
   * Vincular dados Tipo
   */
  dataType?: number;

  /**
   * Vincular ID do dispositivo
   */
  dataDeviceId?: number;

  /**
   * Criado em
   */
  createTime?: string;

  /**
   * Atualizado em
   */
  updateTime?: string;

  /**
   * Stream único 1 Código ， existe indica correto em ao vivo
   */
  streamId?: string;

  /**
   * define se Sim para descreve 1 Sim,0 Não
   */
  enableBroadcast?: number;

  /**
   * extrai esparso depois imagem camada camada nível
   */
  mapLevel?: number;

  // ==================== GB28181 protocolo campo （ sem gb prefixo) ====================
  /**
   * ID auto incremento do banco
   */
  id?: number;

  /**
   * pai Dispositivo Código
   */
  parentDeviceId?: string;

  /**
   * pai Nome do dispositivo
   */
  parentName?: string;

  /**
   * Código
   */
  deviceId?: string;

  /**
   * Nome
   */
  name?: string;

  /**
   * Fabricante do dispositivo
   */
  manufacturer?: string;

  /**
   * Modelo
   */
  model?: string;

  /**
   * Responsável pelo dispositivo
   */
  owner?: string;

  /**
   * região administrativa
   */
  civilCode?: string;

  /**
   * zona de alarme
   */
  block?: string;

  /**
   * Local de instalação
   */
  address?: string;

  /**
   * tem dispositivos filhos(obrigatório)1 tem,0 não há
   */
  parental?: number;

  /**
   * pai ID do nó
   */
  parentId?: string;

  /**
   * modo de segurança da sinalização
   */
  safetyWay?: number;

  /**
   * Forma de registro
   */
  registerWay?: number;

  /**
   * nº de série do certificado
   */
  certNum?: string;

  /**
   * indicador de certificado válido, por padrão é 0;indicador de certificado válido:0:sem efeito 1:tem efeito
   */
  certifiable?: number;

  /**
   * código de motivo inválido(obrigatório para dispositivos com certificado inválido)
   */
  errCode?: number;

  /**
   * fim da validade do certificado(obrigatório para dispositivos com certificado inválido)
   */
  endTime?: string;

  /**
   * propriedade de sigilo(obrigatório)por padrão é 0;0-não sigiloso,1-sigiloso
   */
  secrecy?: number;

  /**
   * Dispositivo/IPv4 do sistema/Endereço IPv6
   */
  ipAddress?: string;

  /**
   * Dispositivo/porta do sistema
   */
  port?: number;

  /**
   * senha do dispositivo
   */
  password?: string;

  /**
   * Status do dispositivo
   */
  status?: string;

  /**
   * Longitude sistema de coordenadas WGS-84
   */
  longitude?: number;

  /**
   * Latitude sistema de coordenadas WGS-84
   */
  latitude?: number;

  /**
   * tipo de estrutura da câmera,identifica o tipo de câmera: 1-Speed dome; 2-Mini dome; 3-Bullet fixa; 4-Bullet motorizada;5-mini dome motorizado;6-panorâmica do dispositivo multissensor/Canal combinado;7-canais divididos do dispositivo multissensor
   */
  ptzType?: number;

  /**
   * extensão do tipo de posição da câmera.1-postos interestaduais,2-órgãos públicos,3-estações e terminais,4-centro amplo local 、5-corpo educação local estabelecimento 、6-comercial centro 、7-locais religiosos,8-entorno de escolas,9-área de segurança sensível Área 、10-cruza geral seco linha
   */
  positionType?: number;

  /**
   * posição de instalação da câmera: externa ou interna.1-externa,2-interna.
   */
  roomType?: number;

  /**
   * usa caminho Propriedade ， 1-gestão segurança 、2-cruza geral 、3-novamente Ponto 。
   */
  useType?: number;

  /**
   * propriedade de iluminação auxiliar da câmera.1-sem iluminação auxiliar;2-iluminação infravermelha;3-iluminação branca;4-iluminação a laser;9-Outros
   */
  supplyLightType?: number;

  /**
   * direção de vigilância da câmera(eixo óptico Direção)Propriedade 。1-leste(oeste para leste)、2-oeste(leste para oeste)、3-sul(norte para sul)、4-norte(sul para norte)、5-sudeste(de noroeste a sudeste)、6-nordeste(de sudoeste a nordeste)、7-sudoeste(de nordeste a sudoeste)、8-noroeste(de sudeste a noroeste)
   */
  directionType?: number;

  /**
   * resoluções suportadas pela câmera,aceita vários valores
   */
  resolution?: string;

  /**
   * organização virtual a que pertence Grupo ID
   */
  businessGroupId?: string;

  /**
   * velocidade de download(opcional),aceita vários valores
   */
  downloadSpeed?: string;

  /**
   * espaço aéreo Código capacidade,obtém o valor 0-Não;1-1 camada de realce(1 camada de realce);2-2 camada de realce(2 camada de realce);3-3 camada de realce(3 camada de realce)
   */
  svcSpaceSupportMod?: number;

  /**
   * h domínio Código capacidade,obtém o valor 0-Não;1-1 camada de realce;2-2 camada de realce;3-3 camada de realce(opcional)
   */
  svcTimeSupportMode?: number;

  /**
   * PTZ Tipo Descrição Texto
   */
  ptzTypeText?: string;

  /**
   * filho Dispositivos
   */
  subCount?: number;

  /**
   * define se contém Áudio
   */
  hasAudio?: boolean;

  /**
   * código Stream identificador ， otimiza antes nível Alta em Dispositivo código Stream identificador ， usa em Selecionar código Stream h grupo torna código Stream identificador 。 Por padrão,null， não Configurações 。 opcional valor: stream/streamnumber/streamprofile/streamMode
   */
  streamIdentification?: string;

  /**
   * Canal Tipo ， Padrão 0, 0： comum Canal ，1 Região 2 Grupo/virtual simulado grupo organiza
   */
  channelType?: number;
}
