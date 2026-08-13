/**
 * JT1078 Informações do dispositivo
 */
export interface Jt1078Device {
  /**
   * Dispositivo id
   */
  deviceId?: string;

  /**
   * Dispositivo Telefone
   */
  mobileNo?: string;

  /**
   * Placa
   */
  plateNo?: string;

  /**
   * equipamento monta id
   */
  agencyId?: number;

  /**
   * empresa equipamento id(pessoa face identifica outro)
   */
  driverId?: number;

  /**
   * Versão do protocolo número
   */
  protocolVersion?: number;

  /**
   * real h Status
   */
  location?: any;

  /**
   * estado domínio ID
   */
  provinceId?: number;

  /**
   * município distrito domínio ID
   */
  cityId?: number;

  /**
   * ID do fabricante
   */
  makerId?: string;

  /**
   * Modelo do terminal
   */
  deviceModel?: string;

  /**
   * Cor da placa
   */
  plateColor?: number | string;

  /**
   * Online
   */
  online?: boolean;
}

