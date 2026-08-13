import request from '@/utils/request'
import {AjaxResult} from "@/types";

/**
 * Buscar Hikvision SDK lista de gravações do dispositivo
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param startTime Início
 * @param endTime Fim
 */
export function queryHaiKangRecord(
    deviceId: number,
    channelId: number,
    startTime: string,
    endTime: string
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getRecMonth/${deviceId}/${channelId}`,
        method: 'get',
        params: {
            startTime,
            endTime
        },
        timeout: 30000
    })
}

export interface HaikangRecordDownloadRequest {
    id: number;
    channelId: number;
    startTime: string;
    endTime: string;
    recordFileType?: number;
}

/**
 * dispositivo Hikvision Gravação direto Baixar e Usuário computador
 * @param data requisição de download
 */
export function downloadHaikangRecordDirect(data: HaikangRecordDownloadRequest): Promise<any> {
    return request({
        url: '/haikang/device/downloadRecordDirect',
        method: 'post',
        data: data,
        responseType: 'blob',
        timeout: 300000
    })
}

/**
 * dispositivo Hikvision Snapshot e Salvar
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param snapshotType Tipo de snapshot
 */
export function captureHaikangAndSave(
    deviceId: number,
    channelId: number,
    snapshotType: string = 'manual'
): Promise<AjaxResult<number>> {
    return request({
        url: `/haikang/device/captureAndSave/${deviceId}/${channelId}`,
        method: 'post',
        params: { snapshotType },
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Informações do dispositivo
 * @param deviceId ID do dispositivo
 */
export function getHaiKangDeviceInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangDeviceInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Armazenamento
 * @param deviceId ID do dispositivo
 */
export function getHaiKangStorageInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangStorageInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Cartão SD
 * @param deviceId ID do dispositivo
 */
export function getHaiKangSDCardInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangSDCardInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Informações de bitrate
 * @param deviceId ID do dispositivo
 */
export function getHaiKangBitrateInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangBitrateInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Status da rede Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangNetworkStatusInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangNetworkStatusInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Versão do software
 * @param deviceId ID do dispositivo
 */
export function getHaiKangSoftwareVersionInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangSoftwareVersionInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Status da gravação Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangRecordStateInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangRecordStateInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision informações de alimentação
 * @param deviceId ID do dispositivo
 */
export function getHaiKangPowerStateInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangPowerStateInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Alarme armar/desarmar Informações
 * @param deviceId ID do dispositivo
 */
export function getHaiKangAlarmArmInfo(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangAlarmArmInfo/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision propriedades da câmera
 * @param deviceId ID do dispositivo
 */
export function getHaiKangCameraInfo(
  deviceId: number
): Promise<AjaxResult<any>> {
  return request({
    url: `/haikang/device/getHaiKangCameraInfo/${deviceId}`,
    method: 'get',
    timeout: 30000
  })
}

/**
 * obtém dados do Hikvision RTSP URL
 * @param deviceId ID do dispositivo
 */
export function getHaiKangRtspUrlInfo(
  deviceId: number
): Promise<AjaxResult<any>> {
  return request({
    url: `/haikang/device/getHaiKangRtspUrlInfo/${deviceId}`,
    method: 'get',
    timeout: 30000
  })
}

/**
 * obtém dados do Hikvision Parâmetros do sistema
 * @param deviceId ID do dispositivo
 */
export function getHaiKangSystemParam(
    deviceId: number
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangSystemParam/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Parâmetros de vídeo
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param streamType Tipo de stream
 */
export function getHaiKangVideoParam(
    deviceId: number,
    channelId: number,
    streamType: string
): Promise<AjaxResult<any>> {
    return request({
        url: `/haikang/device/getHaiKangVideoParam/${deviceId}/${channelId}`,
        method: 'get',
        params: { streamType },
        timeout: 30000
    })
}

/**
 * obtém dados do Hikvision Hora do dispositivo
 * @param deviceId ID do dispositivo
 */
export function getHaiKangDevTime(
    deviceId: number
): Promise<AjaxResult<string>> {
    return request({
        url: `/haikang/device/getHaiKangDevTime/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}

/**
 * configura o Hikvision Hora do dispositivo
 * @param deviceId ID do dispositivo
 * @param time Horário （ formato ：yyyy-MM-dd HH:mm:ss）
 */
export function setHaiKangDevTime(
    deviceId: number,
    time: string
): Promise<AjaxResult<boolean>> {
    return request({
        url: `/haikang/device/setHaiKangDevTime/${deviceId}`,
        method: 'get',
        params: { time },
        timeout: 30000
    })
}

/**
 * Reiniciar dispositivo Hikvision
 * @param deviceId ID do dispositivo
 */
export function rebootHaiKangDevice(
    deviceId: number
): Promise<AjaxResult<boolean>> {
    return request({
        url: `/haikang/device/rebootHaiKangDevice/${deviceId}`,
        method: 'get',
        timeout: 30000
    })
}
