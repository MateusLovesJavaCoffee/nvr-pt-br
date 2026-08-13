/** dispositivo Dahua */
export interface DaHuaDevice {
  /** ID do dispositivo */
  deviceId?: string;
  /** ip */
  ip?: string;
  /** ID de login do dispositivo */
  port?: string;
}

/** dispositivo Dahua Detalhes Informações */
export interface DaHuaDeviceInfo {
  /** Nº de série */
  serialNumber?: string;
  /** Entradas de alarme número */
  alarmInPortNum?: number;
  /** Saídas de alarme número */
  alarmOutPortNum?: number;
  /** Qtd. de discos */
  diskNum?: number;
  /** Tipo de DVR */
  dvrType?: number;
  /** Qtd. de canais */
  channelNum?: number;
  /** Tempo de login esgotado Horário(min) */
  limitLoginTime?: number;
  /** Tentativas de login restantes */
  leftLogTimes?: number;
  /** Tempo restante de bloqueio(s) */
  lockLeftTime?: number;
}

/** dispositivo Dahua Parâmetros do sistema */
export interface DaHuaSystemParam {
  /** Padrão de vídeo */
  videoStandard?: number;
  /** País/Região configuração */
  country?: string;
}

/** dispositivo Dahua Parâmetros de vídeo */
export interface DaHuaVideoParam {
  /** Tipo de stream */
  formatType?: number;
  /** Vídeo habilitado */
  videoEnable?: number;
  /** Vídeo Formato de compressão */
  compression?: number;
  /** Vídeo Largura */
  width?: number;
  /** Vídeo Altura */
  height?: number;
  /** código Stream controle modo */
  bitRateControl?: number;
  /** Vídeo código Stream(kbps) */
  bitRate?: number;
  /** Vídeo FPS */
  frameRate?: number;
  /** Intervalo de quadros I */
  iframeInterval?: number;
  /** Qualidade de imagem */
  imageQuality?: number;
}

/** dispositivo Dahua Vídeo O valor Parâmetro */
export interface DaHuaDeviceVideoParam {
  /** Brilho */
  brightness?: number;
  /** Contraste */
  contrast?: number;
  /** Saturação */
  saturation?: number;
  /** Matiz */
  chroma?: number;
  /** Nitidez */
  sharpness?: number;
  /** Tonalidade */
  hue?: number;
  /** Ganho */
  gain?: number;
  /** Preto e branco */
  blackWhiteMode?: number;
}

/** Dispositivo de armazenamento Partições */
export interface DaHuaStoragePartition {
  name?: string;
  totalSpace?: number;
  freeSpace?: number;
  totalSpaceGB?: number;
  freeSpaceGB?: number;
  state?: number;
}

/** Informações do dispositivo de armazenamento */
export interface DaHuaStorageDevice {
  name?: string;
  totalSpace?: number;
  freeSpace?: number;
  usedSpace?: number;
  totalSpaceGB?: number;
  freeSpaceGB?: number;
  usedSpaceGB?: number;
  usagePercent?: number;
  mediaType?: number;
  mediaTypeDesc?: string;
  busType?: number;
  busTypeDesc?: string;
  volumeType?: number;
  volumeTypeDesc?: string;
  state?: number;
  stateDesc?: string;
  physicNo?: number;
  logicNo?: number;
  parent?: string;
  module?: string;
  serial?: string;
  firmware?: string;
  partitionNum?: number;
  opState?: number;
  opStateDesc?: string;
  partitions?: DaHuaStoragePartition[];
}

/** dispositivo Dahua Armazenamento */
export interface DaHuaStorageInfo {
  storageDevices?: DaHuaStorageDevice[];
}

/** dispositivo Dahua Recursos do sistema Informações */
export interface DaHuaSystemResourceInfo {
  success?: boolean;
  errorMessage?: string;
  cpuUsage?: number;
  memoryUsage?: number;
  /** Taxa de conexão dos canais IP */
  ipChannelIn?: number;
  /** Capacidade de rede restante */
  netRemain?: number;
  /** Capacidade total de rede */
  netCapability?: number;
  /** Capacidade de visualização remota */
  previewRemain?: number;
  /** Capacidade de reprodução remota */
  playBackRemain?: number;
  /** Capacidade de envio remoto */
  netSendRemain?: number;
  /** Capacidade de decodificação */
  decodeAbility?: number;
}

/** Disco Informações */
export interface DaHuaDiskInfo {
  /** Nº do disco */
  diskNumber?: number;
  /** Nº da partição */
  partitionNumber?: number;
  /** Nome do volume */
  volume?: number;
  /** Capacidade restante */
  freeSpace?: number;
  /** Status */
  status?: number;
  /** Sinal */
  signal?: number;
  /** Disco Tipo */
  diskType?: number;
  /** Disco Status */
  diskStatus?: number;
}

/** dispositivo Dahua Cartão SD */
export interface DaHuaSDCardInfo {
    success?: boolean;
    errorMessage?: string;
    exists?: boolean;
    totalSpace?: number;
    freeSpace?: number;
    usedSpace?: number;
    totalSpaceGB?: number;
    freeSpaceGB?: number;
    usedSpaceGB?: number;
    usagePercent?: number;
    state?: number;
    stateDesc?: string;
    /** Qtd. de discos */
    diskCount?: number;
    /** Disco Informações Lista */
    diskList?: DaHuaDiskInfo[];
}

/** dispositivo Dahua Status da gravação Informações */
export interface DaHuaRecordStateInfo {
    success?: boolean;
    errorMessage?: string;
    /** Status geral da gravação */
    wholeRecording?: boolean;
    /** Status geral da codificação */
    wholeEncoding?: boolean;
    /** Status da gravação por canal Lista */
    channelStates?: DaHuaChannelRecordState[];
}

/** Status da gravação por canal */
export interface DaHuaChannelRecordState {
    channelId?: number;
    mainStreamRecording?: boolean;
    extraStream1Recording?: boolean;
    extraStream2Recording?: boolean;
    extraStream3Recording?: boolean;
}

/** dispositivo Dahua informações de alimentação */
export interface DaHuaPowerStateInfo {
    success?: boolean;
    errorMessage?: string;
    /** Alimentação Quantidade */
    powerCount?: number;
    /** Alimentação Lista */
    powerStates?: DaHuaPowerState[];
}

/** Alimentação */
export interface DaHuaPowerState {
    powerId?: number;
    powerName?: string;
    status?: number;
    statusDesc?: string;
    online?: boolean;
}

/** dispositivo Dahua Alarme armar/desarmar Informações */
export interface DaHuaAlarmArmInfo {
    success?: boolean;
    errorMessage?: string;
    /** Alarme Qtd. de canais */
    channelCount?: number;
    /** Alarme Canal Status Lista */
    channelStates?: DaHuaAlarmChannelState[];
}

/** Alarme Canal Status */
export interface DaHuaAlarmChannelState {
    channelId?: number;
    channelName?: string;
    armed?: boolean;
    armType?: number;
    armTypeDesc?: string;
}

/** dispositivo Dahua propriedades da câmera */
export interface DaHuaCameraInfo {
    success?: boolean;
    errorMessage?: string;
    /** câmera Quantidade */
    cameraCount?: number;
    /** câmera Informações Lista */
    cameraList?: DaHuaCamera[];
}

/** câmera Informações */
export interface DaHuaCamera {
    channelId?: number;
    cameraName?: string;
    cameraType?: string;
    online?: boolean;
    status?: number;
    statusDesc?: string;
    manufacturer?: string;
    model?: string;
    serialNumber?: string;
    firmwareVersion?: string;
    ipAddress?: string;
    port?: number;
}

/** dispositivo Dahua RTSP Informações da URL */
export interface DaHuaRtspUrlInfo {
    success?: boolean;
    errorMessage?: string;
    /** URL Quantidade */
    urlCount?: number;
    /** RTSP URL Lista */
    urlList?: DaHuaRtspUrl[];
}

/** RTSP URL */
export interface DaHuaRtspUrl {
    channelId?: number;
    streamType?: string;
    url?: string;
    description?: string;
}

/** dispositivo Dahua Canal Informações do stream */
export interface DaHuaChannelBitrate {
  channelId?: number;
  streamType?: number;
  bitrate?: number;
  bitrateDesc?: string;
}

/** dispositivo Dahua Informações do stream */
export interface DaHuaBitrateInfo {
  success?: boolean;
  errorMessage?: string;
  channelBitrates?: DaHuaChannelBitrate[];
}

/** dispositivo Dahua Status da rede Informações */
export interface DaHuaNetworkStatusInfo {
  success?: boolean;
  errorMessage?: string;
  ipAddress?: string;
  subnetMask?: string;
  gateway?: string;
  macAddress?: string;
  linkStatus?: boolean;
  linkStatusDesc?: string;
  dns1?: string;
  dns2?: string;
  /** Rede define se está disponível */
  networkAvailable?: boolean;
  /** define se tem Rede sem fio */
  hasWireless?: boolean;
}

/** dispositivo Dahua Versão do software */
export interface DaHuaSoftwareVersionInfo {
  success?: boolean;
  errorMessage?: string;
  serialNumber?: string;
  fullVersion?: string;
  deviceModel?: string;
  buildDate?: string;
  hardwareVersion?: string;
  /** Versão do software */
  softwareVersion?: string;
  /** Versão web */
  webVersion?: string;
  /** Versão dos periféricos */
  peripheralVersion?: string;
  /** Versão dos dados geográficos */
  geographyVersion?: string;
  /** Versão do protocolo */
  protocolVersion?: number;
  /** Data de compilação do software */
  softwareBuildDate?: number;
  /** Compilação dos periféricos */
  peripheralBuildDate?: number;
  /** Compilação dos dados geográficos */
  geographyBuildDate?: number;
  /** Hora do hardware */
  hardwareDate?: number;
  /** Data de compilação web */
  webBuildDate?: number;
}

/** Download de gravação Dahua requisição */
export interface DaHuaRecordDownloadRequest {
  /** ID do dispositivo */
  id: number;
  /** ID do canal */
  channelId: number;
  /** Início */
  startTime: string;
  /** Fim */
  endTime: string;
  /** Gravação Tipo de arquivo （0-Stream principal ，1-Stream secundário 1，2-Stream secundário 2） ， opcional */
  recordFileType?: number;
}

/** Download de gravação Dahua resposta */
export interface DaHuaRecordDownloadResponse {
  /** define se Sucesso */
  success: boolean;
  /** Erro Informações */
  errorMessage?: string;
  /** Arquivo local caminho */
  filePath?: string;
  /** Arquivo acessa questão URL */
  fileUrl?: string;
  /** Tamanho do arquivo （ texto nó ） */
  fileSize?: number;
  /** Baixar entra grau （0-100） */
  progress?: number;
}
