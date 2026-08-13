import type { PageDomain, BaseEntity } from "../common";

/** Vídeo monitoramento Configuração do dispositivo paginação Consultar parâmetros */
export interface DeviceQueryParams extends PageDomain {
  /** Nome do dispositivo */
  deviceName?: string;
  /** Endereço IP */
  ipAddress?: string;
  /** tipo de conexão do stream ao vivo(1=RTSP,2=RTMP,3=FLV,4=HLS,5=ONVIF,6=Arquivo de vídeo,7=Hikvision SDK,8=Hikvision ISUP,9=Dahua SDK,10=Uniview SDK,11=Tiandy SDK,12=GB28181,13=PUSH,14=JT1078) */
  type?: string;
  /** Status(ENABLE/DEACTIVATE) */
  status?: string;
  /** Status do dispositivo(OFFLINE=Offline,ON=Online) */
  deviceStatus?: string;
}

/** Vídeo monitoramento informações de configuração do dispositivo */
export interface QsDevice extends BaseEntity {
  /** ID (chave primária) */
  id?: number;
  /** Dispositivo único 1 identificador */
  deviceCode?: string;
  /** Nome do dispositivo */
  deviceName?: string;
  /** Endereço IP */
  ipAddress?: string;
  /** Porta */
  port?: number;
  /** Usuário */
  userName?: string;
  /** Senha */
  password?: string;
  /** tipo de conexão do stream ao vivo(1=RTSP,2=RTMP,3=FLV,4=HLS,5=ONVIF,6=Arquivo de vídeo,7=Hikvision SDK,8=Hikvision ISUP,9=Dahua SDK,10=Uniview SDK,11=Tiandy SDK,12=GB28181,13=PUSH,14=JT1078) */
  type?: string;
  /** Tipo de dispositivo(0=IPC, 1=NVR) */
  deviceType?: number;
  /** Endereço do stream ao vivo */
  liveAddress?: string;
  /** Nº do canal */
  channel?: number;
  /** Alarme Nº do canal */
  alarmChannelId?: number;
  /** Status(ENABLE/DEACTIVATE) */
  status?: string;
  /** Tipo de stream(1=Stream principal,2=Stream secundário,3=na 3 código Stream) */
  streamType?: string;
  /** Longitude */
  longitude?: string;
  /** Latitude */
  latitude?: string;
  /** Código GB28181 */
  gbCode?: string;
  /** Protocolo de transporte(UDP/TCP) */
  protocol?: string;
  /** Status do dispositivo(OFFLINE=Offline,ON=Online) */
  deviceStatus?: string;
  /** Tipo de conexão(1=ativo Adicionar, 2=ativo registra) */
  onlineType?: string;
  /** Ativar Áudio(0=Fechar, 1=Ativar) */
  enableAudio?: string;
  /** Ativar mp4 Gravar(0=Fechar, 1=Ativar) */
  enableMp4?: string;
  /** Stream Status(0=Parar,1=Ao vivo) */
  streamStatus?: string;
  /** Atual puxa Stream usa Stream Servidor de mídia ID */
  mediaServerId?: string;
  /** puxa Stream proxy h zlm Voltar key， usa em Parar puxa Stream proxy */
  streamKey?: string;
  /** define se Sem espectadores h automático Desativar */
  enableDisableNoneReader?: string;
  /** Snapshot */
  snap?: string;
  /** flv tipo (ws/flv） */
  flvType?: string;
  /** omvif Tipo de autenticação （1=WS-UsernameToken,2=Digest） */
  onvifAuth?: string;
  /** onvif Host nome */
  onvifHostName?: string;
  /** Fabricante */
  manufacturer?: string;
  /** Local de instalação */
  address?: string;
  /** 
   * tipo de estrutura da câmera,identifica o tipo de câmera: 1-Speed dome; 2-Mini dome; 3-Bullet fixa; 4-Bullet motorizada;5-mini dome motorizado;6-panorâmica do dispositivo multissensor/Canal combinado;7-canais divididos do dispositivo multissensor 
   */
  ptzType?: number;
  /** gb Dispositivo id */
  gbDeviceId?: string;
  /** gb Canal id */
  gbChannelId?: string;
  /**
   * modo de transmissão do fluxo de dados
   * UDP:transporte UDP
   * TCP-ACTIVE：TCP modo ativo
   * TCP-PASSIVE：TCP modo passivo
   */
  streamMode?: string;
  /** Criado por */
  createBy?: string;
  /** Criado em */
  createTime?: string;
  /** quem atualizou */
  updateBy?: string;
  /** Atualizado em */
  updateTime?: string;
  /** Observação */
  remark?: string;
  /** JT1078-Telefone */
  jtMobileNo?: string;
  /** JT1078-Placa */
  jtPlateNo?: string;
  /** JT1078-Cor da placa */
  jtPlateColor?: string;
  /** Assinatura de catálogo Status 0=não assinado 1=assinado */
  subscribeCatalogStatus?: number;
  /** Alarme assinatura Status 0=não assinado 1=assinado */
  subscribeAlarmStatus?: number;
  /** assinatura Horário */
  subscribeTime?: string;
}

/**
 * Gravar programação-Adicionar/Editar Parâmetro
 */
export interface RecordPlanParam {
  /**
   * Vincular ID do dispositivo Lista
   * registra sentido ： vai para Dispositivo abaixo todos Canal Vincular este Gravar programação
   * se channelId existe ， então este item(ns) não gera efeito
   */
  deviceIds?: number[];

  /**
   * Todos Vincular / Todos Cancelar Vincular
   */
  allLink?: boolean;

  /**
   * Gravar programação ID
   * se ID para vazio ， então indica Excluir Vincular programação
   */
  planId?: number;
}