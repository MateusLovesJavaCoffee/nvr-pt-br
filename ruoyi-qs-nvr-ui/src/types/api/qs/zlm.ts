export interface RTPServerParam {
    /** ID (chave primária) */
    id?: number;

    /** Servidor de mídia player Informações */
    mediaServer?: any; // recomenda-se trocar por um valor específico ZlmMediaServer Tipo

    /** Stream Informações */
    streamInfo?: any; // recomenda-se trocar por um valor específico StreamInfo Tipo

    /** Nome do aplicativo */
    app?: string;

    /** Stream ID */
    streamId?: string;

    /** prévio define SSRC */
    presetSsrc?: string;

    /** está ativo SSRC validação */
    ssrcCheck?: boolean;

    /** define se é Reprodução modo */
    playback?: boolean;

    /** Porta */
    port?: number;

    /** define se apenas automático modo */
    onlyAuto?: boolean;

    /** define se Inativo Áudio */
    disableAudio?: boolean;

    /** define se copia usa Porta */
    reUsePort?: boolean;

    /** SSRC Texto */
    ssrc?: string;

    /** Tipo */
    type?: string;

    /**
     * TCP modo
     * 0: não Ativar TCP Escuta
     * 1: Ativar TCP Escuta
     * 2: TCP ativo conecta conecta modo
     */
    tcpMode?: number;
}

/**
 * Snapshot Parâmetro
 */
export interface Snap {
    /**
     * nome do aplicativo
     */
    app: string;

    /**
     * Stream ID / nome do stream
     */
    stream: string;

    /**
     * original Endereço do stream
     */
    url: string;
}

/**
 * puxa Stream configuração Parâmetros da requisição
 */
export interface PullConfig {
    /**
     * nome do aplicativo
     */
    app: string;

    /**
     * Stream ID / nome do stream
     */
    stream: string;

    /**
     * original RTSP Endereço do stream
     */
    url: string;

    /**
     * Ativo Áudio
     * false: não interpreta Áudio / estático áudio
     * true: interpreta Áudio
     */
    enable_audio: boolean;

    /**
     * Ativo MP4 Gravar
     * false: não Gravar
     * true: Ativar Gravar
     */
    enable_mp4: boolean;

    /**
     * RTP transmissão Tipo
     * "0": normalmente representa UDP
     * "1": normalmente representa TCP
     * ferramenta corpo precisa parâmetro referência ZLMediaKit texto arquivo
     */
    rtp_type: string;

    /**
     * puxa Stream excede h Horário
     * único posição geral comum para s (s)
     */
    timeOut: number;
}

/**
 * Stream Nó de mídia configuração Informações
 */
export interface MediaServer {
    createBy: string | null;
    createTime: string;
    updateBy: string | null;
    updateTime: string;
    remark: string | null;
    id: string;
    ip: string;
    hookIp: string;
    sdpIp: string;
    streamIp: string;
    httpPort: number;
    httpSslPort: number;
    rtmpPort: number;
    rtmpSslPort: number;
    rtpProxyPort: number;
    rtspPort: number;
    rtspSslPort: number;
    flvPort: number;
    flvSslPort: number;
    mp4Port: number;
    mp4SslPort: string | null;
    wsFlvPort: number;
    wsFlvSslPort: number;
    jttProxyPort: number;
    autoConfig: boolean;
    secret: string;
    type: string;
    rtpEnable: boolean;
    rtpPortRange: string;
    sendRtpPortRange: string;
    recordAssistPort: number;
    defaultServer: boolean;
    hookAliveInterval: number;
    recordPath: string;
    recordDay: number;
    transcodeSuffix: string | null;
    serverId: string;
    status: string;
}

/**
 * Stream Código e Status Informações
 */
export interface MediaInfo {
    app: string;
    stream: string;
    mediaServer: MediaServer;
    schema: string;
    readerCount: number;
    videoCodec: string;
    width: number;
    height: number;
    fps: number | null;
    loss: number | null;
    audioCodec: string | null;
    audioChannels: number | null;
    audioSampleRate: number | null;
    duration: number | null;
    online: boolean;
    originType: number;
    originTypeStr: string;
    originUrl: string;
    aliveSecond: number;
    bytesSpeed: number;
    callId: string | null;
    paramMap: Record<string, string>;
    serverId: string;
}

/**
 * Endereço do stream resposta objeto
 */
export interface StreamContent {
    app: string;
    stream: string;
    ip: string | null;
    flv: string;
    https_flv: string;
    ws_flv: string;
    wss_flv: string;
    fmp4: string;
    https_fmp4: string;
    ws_fmp4: string;
    wss_fmp4: string;
    hls: string;
    https_hls: string;
    ws_hls: string;
    wss_hls: string;
    ts: string;
    https_ts: string;
    ws_ts: string;
    wss_ts: string | null;
    rtmp: string;
    rtmps: string | null;
    rtsp: string;
    rtsps: string | null;
    rtc: string;
    rtcs: string;
    mediaServerId: string;
    mediaInfo: MediaInfo;
    startTime: string | null;
    endTime: string | null;
    duration: number | null;
    downLoadFilePath: string | null;
    transcodeStream: string | null;
    progress: number;
    key: string | null;
    serverId: string;
}