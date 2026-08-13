import request from '@/utils/request'
import {HaikangIsupDevice} from "@/types/api";
import {AjaxResult} from "@/types";

// consulta o Hikvision isup Lista de dispositivos
export function listHaiKangIsupDevice(): Promise<AjaxResult<HaikangIsupDevice[]>> {
    return request({
        url: '/haikangIsup/device/list',
        method: 'get',
    })
}

/**
 * Buscar Dispositivo Hikvision ISUP Lista de gravações
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param startTime Início
 * @param endTime Fim
 */
export function queryHaiKangIsupRecord(
    deviceId: number,
    channelId: number,
    startTime: string,
    endTime: string
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getRecMonth/${deviceId}/${channelId}`,
        method: 'get',
        params: {
            startTime,
            endTime
        },
        timeout: 30000
    })
}

/**
 * Reiniciar Dispositivo Hikvision ISUP
 * @param deviceId ID do dispositivo
 */
export function rebootHaiKangIsupDevice(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/rebootHaiKangDevice/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Dispositivo Hikvision ISUP Horário
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupDevTime(deviceId: number): Promise<AjaxResult<string>> {
    return request({
        url: `/haikangIsup/device/getHaiKangDevTime/${deviceId}`,
        method: 'get'
    })
}

/**
 * Configurações Dispositivo Hikvision ISUP Horário
 * @param deviceId ID do dispositivo
 * @param time Horário ， no formato yyyy-MM-dd HH:mm:ss
 */
export function setHaiKangIsupDevTime(deviceId: number, time: string): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/setHaiKangDevTime/${deviceId}`,
        method: 'get',
        params: { time }
    })
}

/**
 * Dispositivo Hikvision ISUP Snapshot e Salvar
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param snapshotType Tipo de snapshot
 */
export function captureHaiKangIsupAndSave(deviceId: number, channelId: number, snapshotType: string): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/captureAndSave/${deviceId}/${channelId}`,
        method: 'post',
        params: { snapshotType }
    })
}

/**
 * Dispositivo Hikvision ISUP Baixar gravação Parâmetros da requisição
 */
export interface HaikangIsupRecordDownloadRequest {
    id: number;
    channelId: number;
    startTime: string;
    endTime: string;
    recordFileType?: number;
}

/**
 * Dispositivo Hikvision ISUP Gravação direto Baixar e Usuário computador
 * @param data requisição de download
 */
export function downloadHaikangIsupRecordDirect(data: HaikangIsupRecordDownloadRequest): Promise<any> {
    return request({
        url: '/haikangIsup/device/downloadRecordDirect',
        method: 'post',
        data: data,
        responseType: 'blob',
        timeout: 300000
    })
}

/**
 * Obter Informações do dispositivo Hikvision ISUP
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupDeviceInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupDeviceInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Armazenamento
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupStorageInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupStorageInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Cartão SD
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupSDCardInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupSDCardInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Informações de bitrate
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupBitrateInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupBitrateInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Status da rede Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupNetworkStatusInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupNetworkStatusInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Versão do software
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupSoftwareVersionInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupSoftwareVersionInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP informações de alimentação
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupPowerStateInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupPowerStateInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP propriedades da câmera
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupCameraInfo(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupCameraInfo/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Parâmetros do sistema
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupSystemParam(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupSystemParam/${deviceId}`,
        method: 'get'
    })
}

/**
 * Obter Hikvision ISUP Parâmetros de vídeo
 * @param deviceId ID do dispositivo
 * @param streamType Stream Tipo
 */
export function getHaiKangIsupVideoParam(deviceId: number, streamType?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupVideoParam/${deviceId}`,
        method: 'get',
        params: { streamType }
    })
}

/**
 * obtém dados do Hikvision Status do sistema Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupSystemStatus(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupSystemStatus/${deviceId}`,
        method: 'get'
    });
}

/**
 * obtém dados do Hikvision Informações do dispositivo （XML formato)
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupDeviceInfoXml(deviceId: number): Promise<AjaxResult<any>> {
    return request({
        url: `/haikangIsup/device/getHaiKangIsupDeviceInfoXml/${deviceId}`,
        method: 'get'
    });
}

/**
 * dispositivo Hikvision Atualização remota Parâmetros da requisição
 */
export interface HaiKangIsupUpgradeRequest {
    deviceId: number;
    ftpServerIp: string;
    ftpServerPort?: number;
    ftpAccount?: string;
    ftpPassword?: string;
    fileName: string;
    channel?: number;
}

/**
 * dispositivo Hikvision Atualização remota
 * @param request atualização Parâmetros da requisição
 */
export function upgradeHaiKangIsupDevice(data: HaiKangIsupUpgradeRequest): Promise<AjaxResult<any>> {
  return request({
    url: '/haikangIsup/device/upgradeHaiKangIsupDevice',
    method: 'post',
    data: data
  });
}

/**
 * Obter Dispositivo Hikvision ISUP configuração Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupDeviceConfig(deviceId: number): Promise<AjaxResult<any>> {
  return request({
    url: `/haikangIsup/device/getHaiKangIsupDeviceConfig/${deviceId}`,
    method: 'get'
  });
}

/**
 * Configurações Dispositivo Hikvision ISUP configuração Informações
 * @param deviceId ID do dispositivo
 * @param config configuração Informações
 */
export function setHaiKangIsupDeviceConfig(deviceId: number, config: any): Promise<AjaxResult<any>> {
  return request({
    url: `/haikangIsup/device/setHaiKangIsupDeviceConfig/${deviceId}`,
    method: 'post',
    data: config
  });
}

/**
 * Obter a versão do Hikvision ISUP
 * @param deviceId ID do dispositivo
 */
export function getHaiKangIsupVersionInfo(deviceId: number): Promise<AjaxResult<any>> {
  return request({
    url: `/haikangIsup/device/getHaiKangIsupVersionInfo/${deviceId}`,
    method: 'get'
  });
}

