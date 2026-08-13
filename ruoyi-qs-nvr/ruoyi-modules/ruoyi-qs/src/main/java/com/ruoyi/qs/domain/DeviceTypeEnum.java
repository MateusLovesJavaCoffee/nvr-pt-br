package com.ruoyi.qs.domain;

/**
 * 收录行业编码
 */
public enum DeviceTypeEnum {
    DVR("111", "DVR Código", "Dispositivo principal de campo"),
    VIDEO_SERVER("112", "Servidor de vídeo", "Dispositivo principal de campo"),
    ENCODER("113", "Encoder", "Dispositivo principal de campo"),
    DECODER("114", "Decoder", "Dispositivo principal de campo"),
    VIDEO_SWITCHING_MATRIX("115", "Matriz de vídeo", "Dispositivo principal de campo"),
    AUDIO_SWITCHING_MATRIX("116", "Matriz de áudio", "Dispositivo principal de campo"),
    ALARM_CONTROLLER("117", "Central de alarme", "Dispositivo principal de campo"),
    NVR("118", "Rede Vídeo Gravação equipamento （NVR） Código", "Dispositivo principal de campo"),
    RESERVE("119", "Reservado", "Dispositivo principal de campo"),
    ONLINE_VIDEO_IMAGE_INFORMATION_ACQUISITION_SYSTEM("120", "Sistema de captura de imagem online", "Dispositivo principal de campo"),
    VIDEO_CHECKPOINT("121", "Ponto de fiscalização de tráfego", "Dispositivo principal de campo"),
    MULTI_CAMERA_DEVICE("122", "Dispositivo multissensor", "Dispositivo principal de campo"),
    PARKING_LOT_ENTRANCE_AND_EXIT_CONTROL_EQUIPMENT("123", "Controle de acesso de estacionamento", "Dispositivo principal de campo"),
    PERSONNEL_ACCESS_CONTROL_EQUIPMENT("124", "Controle de acesso de pessoas", "Dispositivo principal de campo"),
    SECURITY_INSPECTION_EQUIPMENT("125", "Equipamento de inspeção", "Dispositivo principal de campo"),
    HVR("130", "misto combina Disco Gravação equipamento （HVR） Código", "Dispositivo principal de campo"),
    CAMERA("131", "Câmera", "Periférico de campo"),
    IPC("132", "Rede câmera （IPC）/Online Vídeo Imagem Informações adota conjunto Dispositivo Código", "Periférico de campo"),
    MONITOR("133", "Monitor", "Periférico de campo"),
    ALARM_INPUT_DEVICE("134", "Entrada de alarme (infravermelho, fumaça, controle de acesso)", "Periférico de campo"),
    ALARM_OUTPUT_DEVICE("135", "Saída de alarme Dispositivo Código(sirene, luz)", "Periférico de campo"),
    VOICE_INPUT_DEVICE("136", "Entrada de áudio", "Periférico de campo"),
    VOICE_OUTPUT_DEVICE("137", "Saída de áudio", "Periférico de campo"),
    MOBILE_TRANSMISSION_EQUIPMENT("138", "Dispositivo de transmissão móvel", "Periférico de campo"),
    OTHER_PERIPHERAL_DEVICES("139", "Outro periférico", "Periférico de campo"),
    ALARM_OUTPUT_DEVICE2("140", "Saída de alarme Dispositivo Código(relé ou acionador)", "Periférico de campo"),
    BARRIER_GATE("141", "Cancela(controle de passagem de veículos)", "Periférico de campo"),
    SMART_DOOR("142", "Porta automatizada(controle pessoa pessoa geral linha)", "Periférico de campo"),
    VOUCHER_RECOGNITION_UNIT("143", "Unidade de identificação de credencial", "Periférico de campo"),
    CENTRAL_SIGNALING_CONTROL_SERVER("200", "Servidor central de sinalização", "Dispositivo de plataforma"),
    WEB_APPLICATION_SERVER("201", "Web Aplicativo Servidor Código", "Dispositivo de plataforma"),
    PROXY_SERVER("203", "Servidor proxy", "Dispositivo de plataforma"),
    SECURITY_SERVER("204", "Servidor de segurança", "Dispositivo de plataforma"),
    ALARM_SERVER("205", "Servidor de alarmes", "Dispositivo de plataforma"),
    DATABASE_SERVER("206", "Servidor de banco de dados", "Dispositivo de plataforma"),
    GIS_SERVER("207", "GIS Servidor Código", "Dispositivo de plataforma"),
    MANAGER_SERVER("208", "Servidor de gerenciamento", "Dispositivo de plataforma"),
    ACCESS_GATEWAY("209", "Gateway de acesso", "Dispositivo de plataforma"),
    MEDIA_STORAGE_SERVER("210", "Servidor de armazenamento de mídia", "Dispositivo de plataforma"),
    SIGNALING_SECURITY_ROUTING_GATEWAY("211", "Gateway de roteamento seguro de sinalização", "Dispositivo de plataforma"),
    BUSINESS_GROUP("215", "Grupo de negócio", "Dispositivo de plataforma"),
    VIRTUAL_ORGANIZATION("216", "Organização virtual", "Dispositivo de plataforma"),
    CENTRAL_USER("300", "Usuário central", "Usuário central"),
    END_USER("400", "Usuário final", "Usuário final"),
    VIDEO_IMAGE_INFORMATION_SYNTHESIS("500", "Plataforma integrada de imagem", "Servidor externo da plataforma"),
    VIDEO_IMAGE_INFORMATION_OPERATION_AND_MAINTENANCE_MANAGEMENT("501", "Plataforma de operação e manutenção de imagem", "Servidor externo da plataforma"),
    VIDEO_IMAGE_ANALYSIS("502", "Sistema de análise de imagem", "Servidor externo da plataforma"),
    VIDEO_IMAGE_INFORMATION_DATABASE("503", "Banco de dados de imagem", "Servidor externo da plataforma"),
    VIDEO_IMAGE_ANALYSIS_EQUIPMENT("505", "Equipamento de análise de imagem", "Servidor externo da plataforma"),
    ;

    /**
     * 编号
     */
    private final String name;

    /**
     * 名称
     */
    private String code;

    /**
     * 归属名称
     */
    private String ownerName;

    DeviceTypeEnum(String code, String name, String ownerName) {
        this.name = name;
        this.code = code;
        this.ownerName = ownerName;
    }

    public String getName() {
        return name;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getOwnerName() {
        return ownerName;
    }

    public void setOwnerName(String ownerName) {
        this.ownerName = ownerName;
    }
}
