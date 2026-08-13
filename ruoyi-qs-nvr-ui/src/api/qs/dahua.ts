import request from '@/utils/request'
import {
  DaHuaDevice,
  DaHuaDeviceInfo,
  DaHuaSystemParam,
  DaHuaVideoParam,
  DaHuaDeviceVideoParam,
  DaHuaStorageInfo,
  DaHuaSystemResourceInfo,
  DaHuaSDCardInfo,
  DaHuaBitrateInfo,
  DaHuaNetworkStatusInfo,
  DaHuaSoftwareVersionInfo,
  DaHuaRecordStateInfo,
  DaHuaPowerStateInfo,
  DaHuaAlarmArmInfo,
  DaHuaCameraInfo,
  DaHuaRtspUrlInfo,
  DaHuaRecordDownloadRequest,
  DaHuaRecordDownloadResponse
} from "@/types/api/qs/dahua";
import {AjaxResult} from "@/types";

// Buscar dispositivo Dahua Lista
export function listDaHuaDevice(): Promise<AjaxResult<DaHuaDevice[]>> {
  return request({
    url: '/dahua/device/list',
    method: 'get',
  })
}

/**
 * Buscar dispositivo Dahua Lista de gravações
 * @param id ID do dispositivo
 * @param channelId ID do canal
 * @param startTime Início
 * @param endTime Fim
 */
export function queryDaHuaRecord(
  id: number,
  channelId: number,
  startTime: string,
  endTime: string
): Promise<AjaxResult<any>> {
  return request({
    url: `/dahua/device/queryRecord/${id}/${channelId}`,
    method: 'get',
    params: {
      startTime,
      endTime
    },
    timeout: 30000
  })
}

/**
 * dispositivo Dahua Obter hora
 * @param ip IP do dispositivo
 */
export function getDaHuaTime(ip: string): Promise<AjaxResult<string>> {
  return request({
    url: `/dahua/device/getTime/${ip}`,
    method: 'post'
  })
}

/**
 * dispositivo Dahua Configurações Horário
 * @param id ID do dispositivo
 * @param date Data e hora
 * @param type Tipo
 */
export function setDaHuaTime(id: number, date: string, type: boolean): Promise<AjaxResult<boolean>> {
  return request({
    url: `/dahua/device/setTime/${id}`,
    method: 'get',
    params: {
      date,
      type
    }
  })
}

/**
 * dispositivo Dahua Reiniciar
 * @param id ID do dispositivo
 */
export function rebootDaHuaDevice(id: number): Promise<AjaxResult<boolean>> {
  return request({
    url: `/dahua/device/reboot/${id}`,
    method: 'get'
  })
}

/**
 * obtém os detalhes do dispositivo Dahua
 * @param id ID do dispositivo
 */
export function getDaHuaDeviceInfo(id: number): Promise<AjaxResult<DaHuaDeviceInfo>> {
  return request({
    url: `/dahua/device/deviceInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém os detalhes do dispositivo Dahua(geral passou IP)
 * @param ip IP do dispositivo
 */
export function getDaHuaDeviceInfoByIp(ip: string): Promise<AjaxResult<DaHuaDeviceInfo>> {
  return request({
    url: `/dahua/device/deviceInfoByIp/${ip}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Parâmetros do sistema
 * @param id ID do dispositivo
 */
export function getDaHuaSystemParam(id: number): Promise<AjaxResult<DaHuaSystemParam>> {
  return request({
    url: `/dahua/device/systemParam/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Parâmetros de vídeo
 * @param id ID do dispositivo
 * @param channelId ID do canal
 * @param streamType Tipo de stream
 */
export function getDaHuaVideoParam(id: number, channelId: number, streamType: number): Promise<AjaxResult<DaHuaVideoParam>> {
  return request({
    url: `/dahua/device/videoParam/${id}/${channelId}`,
    method: 'get',
    params: {
      streamType
    }
  })
}

/**
 * obtém o dispositivo Dahua Vídeo O valor Parâmetro
 * @param id ID do dispositivo
 * @param channelId ID do canal
 */
export function getDaHuaDeviceVideoParam(id: number, channelId: number): Promise<AjaxResult<DaHuaDeviceVideoParam>> {
  return request({
    url: `/dahua/device/deviceVideoParam/${id}/${channelId}`,
    method: 'get'
  })
}

/**
 * Configurações dispositivo Dahua Parâmetros de vídeo
 * @param id ID do dispositivo
 * @param channelId ID do canal
 * @param streamType Tipo de stream
 * @param param Parâmetros de vídeo
 */
export function setDaHuaVideoParam(id: number, channelId: number, streamType: number, param: DaHuaVideoParam): Promise<AjaxResult<boolean>> {
  return request({
    url: `/dahua/device/videoParam/${id}/${channelId}`,
    method: 'put',
    params: {
      streamType
    },
    data: param
  })
}

/**
 * Configurações dispositivo Dahua Vídeo O valor Parâmetro
 * @param id ID do dispositivo
 * @param channelId ID do canal
 * @param param Vídeo O valor Parâmetro
 */
export function setDaHuaDeviceVideoParam(id: number, channelId: number, param: DaHuaDeviceVideoParam): Promise<AjaxResult<boolean>> {
  return request({
    url: `/dahua/device/deviceVideoParam/${id}/${channelId}`,
    method: 'put',
    data: param
  })
}

/**
 * dispositivo Dahua Snapshot e Salvar
 * @param id ID do dispositivo
 * @param channelId ID do canal
 * @param snapshotType Tipo de snapshot
 */
export function captureDaHuaAndSave(id: number, channelId: number, snapshotType: string = 'manual'): Promise<AjaxResult<number>> {
  return request({
    url: `/dahua/device/captureAndSave/${id}/${channelId}`,
    method: 'post',
    params: { snapshotType }
  })
}

/**
 * obtém o dispositivo Dahua Armazenamento
 * @param id ID do dispositivo
 */
export function getDaHuaStorageInfo(id: number): Promise<AjaxResult<DaHuaStorageInfo>> {
  return request({
    url: `/dahua/device/storageInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Recursos do sistema Informações
 * @param id ID do dispositivo
 */
export function getDaHuaSystemResourceInfo(id: number): Promise<AjaxResult<DaHuaSystemResourceInfo>> {
  return request({
    url: `/dahua/device/systemResourceInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Cartão SD
 * @param id ID do dispositivo
 */
export function getDaHuaSDCardInfo(id: number): Promise<AjaxResult<DaHuaSDCardInfo>> {
  return request({
    url: `/dahua/device/sdCardInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Informações do stream
 * @param id ID do dispositivo
 */
export function getDaHuaBitrateInfo(id: number): Promise<AjaxResult<DaHuaBitrateInfo>> {
  return request({
    url: `/dahua/device/bitrateInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Status da rede Informações
 * @param id ID do dispositivo
 */
export function getDaHuaNetworkStatusInfo(id: number): Promise<AjaxResult<DaHuaNetworkStatusInfo>> {
  return request({
    url: `/dahua/device/networkStatusInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Versão do software
 * @param id ID do dispositivo
 */
export function getDaHuaSoftwareVersionInfo(id: number): Promise<AjaxResult<DaHuaSoftwareVersionInfo>> {
  return request({
    url: `/dahua/device/softwareVersionInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Status da gravação Informações
 * @param id ID do dispositivo
 */
export function getDaHuaRecordStateInfo(id: number): Promise<AjaxResult<DaHuaRecordStateInfo>> {
  return request({
    url: `/dahua/device/recordStateInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua informações de alimentação
 * @param id ID do dispositivo
 */
export function getDaHuaPowerStateInfo(id: number): Promise<AjaxResult<DaHuaPowerStateInfo>> {
  return request({
    url: `/dahua/device/powerStateInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua Alarme armar/desarmar Informações
 * @param id ID do dispositivo
 */
export function getDaHuaAlarmArmInfo(id: number): Promise<AjaxResult<DaHuaAlarmArmInfo>> {
  return request({
    url: `/dahua/device/alarmArmInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua propriedades da câmera
 * @param id ID do dispositivo
 */
export function getDaHuaCameraInfo(id: number): Promise<AjaxResult<DaHuaCameraInfo>> {
  return request({
    url: `/dahua/device/cameraInfo/${id}`,
    method: 'get'
  })
}

/**
 * obtém o dispositivo Dahua RTSP Informações da URL
 * @param id ID do dispositivo
 */
export function getDaHuaRtspUrlInfo(id: number): Promise<AjaxResult<DaHuaRtspUrlInfo>> {
  return request({
    url: `/dahua/device/rtspUrlInfo/${id}`,
    method: 'get'
  })
}

/**
 * Download de gravação Dahua （ Voltar Arquivo Informações ）
 * @param req requisição de download Parâmetro
 */
export function downloadDaHuaRecord(data: DaHuaRecordDownloadRequest): Promise<AjaxResult<DaHuaRecordDownloadResponse>> {
  return request({
    url: '/dahua/device/downloadRecord',
    method: 'post',
    data: data,
    timeout: 300000 // timeout de 5 minutos
  })
}

/**
 * dispositivo Dahua Gravação direto Baixar e Usuário computador
 * @param req requisição de download Parâmetro
 */
export function downloadDaHuaRecordDirect(data: DaHuaRecordDownloadRequest): Promise<any> {
  return request({
    url: '/dahua/device/downloadRecordDirect',
    method: 'post',
    data: data,
    responseType: 'blob',
    timeout: 300000 // timeout de 5 minutos
  })
}