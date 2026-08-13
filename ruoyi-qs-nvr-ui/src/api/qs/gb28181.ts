import request from '@/utils/request'
import type { AjaxResult } from '@/types'
import type { Gb28181Device, Gb28181Channel } from '@/types/api/qs/gb28181'

/**
 * Obter todos Dispositivo GB28181
 */
export function getAllDevices(): Promise<AjaxResult<Gb28181Device[]>> {
  return request({
    url: '/gb28181/device/getAllDevices',
    method: 'get'
  })
}

/**
 * conforme Dispositivo GB28181 Obter todos Canal
 * @param gbDeviceId Código do dispositivo
 */
export function getChannelsByDeviceId(gbDeviceId: string): Promise<AjaxResult<Gb28181Channel[]>> {
  return request({
    url: `/gb28181/device/getChannelsByDeviceId/${gbDeviceId}`,
    method: 'get'
  })
}

/**
 * Buscar lista de gravações do dispositivo
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal
 * @param startTime Início
 * @param endTime Fim
 */
export function queryDeviceRecord(
  deviceId: string,
  channelId: string,
  startTime: string,
  endTime: string
): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/queryRecord/${deviceId}/${channelId}`,
    method: 'get',
    params: {
      startTime,
      endTime
    },
    timeout: 30000
  })
}

/**
 * atualiza o status e os canais do dispositivo
 * @param gbDeviceId ID do dispositivo GB28181
 */
export function refreshDevice(gbDeviceId: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/refresh/${gbDeviceId}`,
    method: 'post'
  })
}

/**
 * remoto processo Reiniciar Dispositivo
 * @param gbDeviceId ID do dispositivo GB28181
 */
export function rebootGb28181Device(gbDeviceId: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/reboot/${gbDeviceId}`,
    method: 'post'
  })
}

/**
 * Controle de gravação
 * @param gbDeviceId ID do dispositivo GB28181
 * @param channelId Canal GB28181 Código
 * @param recordCmd Comando de gravação ：0-Parar gravação ，1-Iniciar gravação ，2-Gravação programada
 * @param streamNumber Tipo de stream ：0-Stream principal ，1-Stream secundário 1，2-Stream secundário 2， com este tipo envia ， por padrão é 0
 */
export function recordCmd(gbDeviceId: string, channelId: string, recordCmd: string, streamNumber?: number): Promise<AjaxResult<any>> {
  return request({
    url: '/gb28181/device/record/cmd',
    method: 'post',
    params: {
      gbDeviceId,
      channelId,
      recordCmd,
      streamNumber
    }
  })
}

/**
 * Buscar Status do dispositivo
 * @param deviceId ID do dispositivo
 */
export function queryDeviceStatus(deviceId: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/status/${deviceId}`,
    method: 'get'
  })
}

/**
 * Buscar Informações do dispositivo
 * @param deviceId ID do dispositivo
 */
export function queryDeviceInfo(deviceId: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/info/${deviceId}`,
    method: 'get'
  })
}

/**
 * Buscar Configuração do dispositivo
 * @param deviceId ID do dispositivo
 * @param configType Tipo de configuração ， vários usa/min separa
 */
export function queryDeviceConfig(deviceId: string, configType: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/config/${deviceId}`,
    method: 'get',
    params: { configType },
    timeout: 30000
  })
}

/**
 * assinatura Dispositivo Pasta
 * @param qsDeviceId ID (chave primária) de QsDevice
 */
export function subscribeCatalog(qsDeviceId: number): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/subscribe/catalog/${qsDeviceId}`,
    method: 'get'
  })
}

/**
 * cancela a assinatura Dispositivo Pasta
 * @param qsDeviceId ID (chave primária) de QsDevice
 */
export function unsubscribeCatalog(qsDeviceId: number): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/unsubscribe/catalog/${qsDeviceId}`,
    method: 'get'
  })
}

/**
 * Editar Configuração do dispositivo
 * @param deviceId ID do dispositivo
 * @param config configuração dados
 */
export function updateDeviceConfig(deviceId: string, config: any): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/config/${deviceId}`,
    method: 'post',
    data: config,
    timeout: 30000
  })
}

/**
 * consulta a posição de vigília
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 */
export function queryHomePosition(deviceId: string, channelId?: string): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/homePosition/${deviceId}`,
    method: 'get',
    params: { channelId },
    timeout: 30000
  })
}

/**
 * define a posição de vigília
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param config Posição de vigília configuração
 */
export function updateHomePosition(deviceId: string, channelId?: string, config?: any): Promise<AjaxResult<any>> {
  return request({
    url: `/gb28181/device/homePosition/${deviceId}`,
    method: 'post',
    params: { channelId },
    data: config,
    timeout: 30000
  })
}

/**
 * Buscar Lista de tours
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 */
export function queryCruiseTrackList(deviceId: string, channelId?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/cruiseTrackList/${deviceId}`,
        method: 'get',
        params: { channelId },
        timeout: 30000
    })
}

/**
 * Buscar Tour
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param number Nº do tour ：0-na 1 item trajeto trajeto ，1-na 2 item trajeto trajeto
 */
export function queryCruiseTrack(deviceId: string, channelId?: string, number?: number): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/cruiseTrack/${deviceId}`,
        method: 'get',
        params: { channelId, number },
        timeout: 30000
    })
}

/**
 * PTZ preciso padrão Status Buscar
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 */
export function queryPTZPosition(deviceId: string, channelId?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/ptzPosition/${deviceId}`,
        method: 'get',
        params: { channelId },
        timeout: 30000
    })
}

/**
 * Status do cartão SD Buscar
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 */
export function querySDCardStatus(deviceId: string, channelId?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/sdCardStatus/${deviceId}`,
        method: 'get',
        params: { channelId },
        timeout: 30000
    })
}

/**
 * Iniciar tour
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param cruiseId nº do grupo de tour
 */
export function startCruise(deviceId: string, channelId?: string, cruiseId?: number): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/cruise/start/${deviceId}`,
        method: 'get',
        params: { channelId, cruiseId },
        timeout: 30000
    })
}

/**
 * Parar tour
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param cruiseId nº do grupo de tour
 */
export function stopCruise(deviceId: string, channelId?: string, cruiseId?: number): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/cruise/stop/${deviceId}`,
        method: 'get',
        params: { channelId, cruiseId },
        timeout: 30000
    })
}

/**
 * Alarme copia posição controle
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param alarmMethod Alarme Forma (opcional) ，0-Todos ，1-energia diálogo Alarme ，2-Dispositivo Alarme ，3-alarme por SMS,4-GPS Alarme ，5-Vídeo Alarme ，6-Dispositivo falha falha Alarme ，7-Outros Alarme
 * @param alarmType Tipo de alarme (opcional)
 */
export function alarmResetControl(deviceId: string, channelId?: string, alarmMethod?: string, alarmType?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/alarmReset/${deviceId}`,
        method: 'post',
        params: { channelId, alarmMethod, alarmType },
        timeout: 30000
    })
}

/**
 * força controla fecha chave quadro controle
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 */
export function iFrameControl(deviceId: string, channelId?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/iFrame/${deviceId}`,
        method: 'post',
        params: { channelId },
        timeout: 30000
    })
}

/**
 * Posição de vigília controle
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param deviceConfig Configuração do dispositivo ， pacote contém Posição de vigília configuração
 */
export function homePositionControl(deviceId: string, channelId?: string, deviceConfig?: any): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/homePosition/control/${deviceId}`,
        method: 'post',
        params: { channelId },
        data: deviceConfig,
        timeout: 30000
    })
}

/**
 * Controle PTZ preciso
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param ptzPreciseCtrl Controle PTZ preciso Parâmetro
 */
export function ptzPreciseControl(deviceId: string, channelId?: string, ptzPreciseCtrl?: any): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/ptzPrecise/${deviceId}`,
        method: 'post',
        params: { channelId },
        data: ptzPreciseCtrl,
        timeout: 30000
    })
}

/**
 * Dispositivo software item atualização controle
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param firmware Dispositivo Versão do firmware
 * @param fileURL atualização Arquivo concluído inteiro caminho
 * @param manufacturer Fabricante do dispositivo
 * @param sessionID vai diálogo ID
 */
export function deviceUpgradeControl(deviceId: string, channelId?: string, firmware?: string, fileURL?: string, manufacturer?: string, sessionID?: string): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/deviceUpgrade/${deviceId}`,
        method: 'post',
        params: { channelId, firmware, fileURL, manufacturer, sessionID },
        timeout: 30000
    })
}

/**
 * Armazenamento Cartão Formatar controle
 * @param deviceId ID do dispositivo
 * @param channelId ID do canal(opcional)
 * @param sdCardId Nº do cartão SD（0 para todos os cartões ）
 */
export function formatSDCardControl(deviceId: string, channelId?: string, sdCardId?: number): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/formatSDCard/${deviceId}`,
        method: 'post',
        params: { channelId, sdCardId },
        timeout: 30000
    })
}

/**
 * item rótulo segue rastreia controle
 * @param deviceId Dispositivo GB28181 Código （ Speed dome Canal ）
 * @param channelId Canal GB28181 Código （ opcional ， indica Speed dome Canal ）
 * @param targetTrack segue rastreia Tipo ：Auto/Manual/Stop
 * @param deviceId2 item rótulo Dispositivo Código （ opcional ， indica Panorâmica mútuo equipamento Panorâmica ID do canal）
 * @param targetArea item rótulo Área （ opcional ， Manual segue rastreia h precisa de ）
 */
export function targetTrackControl(deviceId: string, channelId?: string, targetTrack?: string, deviceId2?: string, targetArea?: any): Promise<AjaxResult<any>> {
    return request({
        url: `/gb28181/device/targetTrack/${deviceId}`,
        method: 'post',
        params: { channelId, targetTrack, deviceId2 },
        data: targetArea,
        timeout: 30000
    })
}
