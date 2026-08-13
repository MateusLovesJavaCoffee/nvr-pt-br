import request from '@/utils/request'
import {OnvifDevice, WSDiscoveryDevice, WSOnvifDevice} from "@/types/api";
import {AjaxResult} from "@/types";

// Obter onvif Lista de dispositivos
export function getOnvifDeviceList(): Promise<AjaxResult<WSDiscoveryDevice[]>> {
    return request({
        url: '/onvif/device/getOnvifDeviceList',
        method: 'get',
        timeout: 20000
    })
}

// validação login onvif Dispositivo
export function onvifLogin(data: WSOnvifDevice): Promise<AjaxResult<OnvifDevice>> {
    return request({
        url: '/onvif/device/login',
        method: 'post',
        data,
        timeout: 20000
    })
}

/**
 * Buscar Dispositivo ONVIF Lista de gravações
 * @param deviceIp IP do dispositivo
 * @param username Usuário
 * @param password Senha
 * @param startTime Início
 * @param endTime Fim
 */
export function queryOnvifRecord(
    deviceIp: string,
    username: string,
    password: string,
    startTime: string,
    endTime: string
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/queryRecord`,
        method: 'get',
        params: {
            deviceIp,
            username,
            password,
            startTime,
            endTime
        },
        timeout: 30000
    })
}

/**
 * Dispositivo ONVIF Reiniciar
 * @param deviceIp IP do dispositivo
 * @param username Usuário
 * @param password Senha
 */
export function restartOnvifDevice(
  deviceId: number
): Promise<AjaxResult<any>> {
  return request({
    url: `/onvif/device/rebootOnvifDevice/${deviceId}`,
    method: 'get',
    timeout: 30000
  })
}

/**
 * Dispositivo ONVIF Sincronizar hora
 * @param deviceId ID do dispositivo
 * @param dateTime precisa Configurações Horário （ opcional ， não envia então usa Servidor Horário ）
 */
export function syncOnvifDeviceTime(
  deviceId: number,
  dateTime?: string
): Promise<AjaxResult<any>> {
  return request({
    url: `/onvif/device/syncOnvifDeviceTime/${deviceId}`,
    method: 'get',
    params: dateTime ? { dateTime } : undefined,
    timeout: 30000
  })
}

/**
 * Obter Dispositivo ONVIF Horário
 * @param deviceId ID do dispositivo
 */
export function getOnvifDeviceTime(
  deviceId: number
): Promise<AjaxResult<any>> {
  return request({
    url: `/onvif/device/getOnvifDeviceTime/${deviceId}`,
    method: 'get',
    timeout: 30000
  })
}

/**
 * Obter Dispositivo ONVIF Informações
 * @param deviceId ID do dispositivo
 */
export function getOnvifDeviceInfo(
  deviceId: number
): Promise<AjaxResult<any>> {
  return request({
    url: `/onvif/device/getOnvifDeviceInfo/${deviceId}`,
    method: 'get',
    timeout: 30000
  })
}

/**
 * Dispositivo ONVIF Snapshot e Salvar
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param snapshotType Tipo de snapshot
 */
export function captureOnvifAndSave(
    deviceId: number,
    channelId: number,
    snapshotType: string = 'manual'
): Promise<AjaxResult<number>> {
    return request({
        url: `/onvif/device/captureAndSave/${deviceId}/${channelId}`,
        method: 'post',
        params: { snapshotType },
        timeout: 30000
    })
}

/**
 * Obter Dispositivo ONVIF Configuração de armazenamento
 * @param deviceId ID do dispositivo
 */
export function getOnvifStorageConfigurations(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getStorageConfigurations/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * Obter Dispositivo ONVIF Capacidade de armazenamento
 * @param deviceId ID do dispositivo
 */
export function getOnvifStorageCapabilities(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getStorageCapabilities/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * Obter Dispositivo ONVIF Status do armazenamento
 * @param deviceId ID do dispositivo
 */
export function getOnvifStorageState(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getStorageState/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração da interface de rede
 * @param deviceId ID do dispositivo
 */
export function getOnvifNetworkInterfaces(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getNetworkInterfaces/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração dos protocolos de rede
 * @param deviceId ID do dispositivo
 */
export function getOnvifNetworkProtocols(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getNetworkProtocols/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração da fonte de vídeo
 * @param deviceId ID do dispositivo
 */
export function getOnvifVideoSourceConfigs(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getVideoSourceConfigs/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração do codificador de vídeo
 * @param deviceId ID do dispositivo
 */
export function getOnvifVideoEncoderConfigs(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getVideoEncoderConfigs/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração da fonte de áudio
 * @param deviceId ID do dispositivo
 */
export function getOnvifAudioSourceConfigs(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getAudioSourceConfigs/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração do codificador de áudio
 * @param deviceId ID do dispositivo
 */
export function getOnvifAudioEncoderConfigs(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getAudioEncoderConfigs/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}

/**
 * Obter ONVIF Configuração da saída de vídeo
 * @param deviceId ID do dispositivo
 */
export function getOnvifVideoOutputConfigs(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/onvif/device/getVideoOutputConfigs/${deviceId}`,
        method: 'get',
        timeout: 30000
    });
}
