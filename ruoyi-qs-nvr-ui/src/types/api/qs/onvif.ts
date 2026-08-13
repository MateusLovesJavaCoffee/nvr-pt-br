/**
 * WSDiscoveryDevice Voltar Tipo de front-end
 */
export interface WSDiscoveryDevice {
    hostName: string;
    ip: string;
}

/**
 * WSOnvifDevice Informações do dispositivo Tipo
 */
export interface WSOnvifDevice {
    /**
     * IP Endereço
     */
    ip: string;

    /**
     * Autenticação Forma
     */
    auth: string;

    /**
     * Host Nome
     */
    hostName: string;

    /**
     * Usuário
     */
    username: string;

    /**
     * Senha
     */
    password: string;
}

/**
 * OnvifDevice Informações do dispositivo Tipo
 */
export interface OnvifDevice {
    /**
     * IP Endereço
     */
    ip: string;

    /**
     * Usuário
     */
    userName: string;

    /**
     * Senha
     */
    password: string;

    /**
     * Host Nome
     */
    hostName: string;

    /**
     * Fabricante do dispositivo
     */
    firm: string;

    /**
     * Modelo
     */
    model: string;

    /**
     * Versão do firmware
     */
    firmwareVersion: string;

    /**
     * Speed dome vários item Reproduzir Stream URI Lista
     */
    streamUris: string[];
}