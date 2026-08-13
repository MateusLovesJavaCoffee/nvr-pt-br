import request from '@/utils/request'
import type { AjaxResult } from '@/types'
import type { Jt1078Device } from '@/types/api/qs/jt1078'

export function getAllDevice(): Promise<AjaxResult<Jt1078Device[]>> {
  return request({
    url: '/jt1078/device/allList',
    method: 'get'
  })
}

/**
 * Buscar JT1078 lista de gravações do dispositivo
 * @param mobileNo Telefone
 * @param channelNo Nº do canal
 * @param startTime Início
 * @param endTime Fim
 */
export function queryJt1078Record(
    mobileNo: string,
    channelNo: number,
    startTime: string,
    endTime: string
): Promise<AjaxResult<any>> {
    return request({
        url: `/jt1078/queryRecord/${mobileNo}/${channelNo}`,
        method: 'get',
        params: {
            startTime,
            endTime
        },
        timeout: 30000
    })
}

/**
 * 8104 Buscar Parâmetros do terminal
 * @param data corpo da mensagem
 */
export function queryTerminalParams(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8104',
    method: 'post',
    data
  })
}

/**
 * 8103 Configurações Parâmetros do terminal
 * @param data dados dos parâmetros
 */
export function setTerminalParams(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8103',
    method: 'post',
    data
  })
}

/**
 * 8106 consulta um parâmetro específico do terminal
 * @param data dados dos parâmetros
 */
export function querySpecificTerminalParams(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8106',
    method: 'post',
    data
  })
}

/**
 * 8105 Controle do terminal
 * @param data controle dados
 */
export function terminalControl(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8105',
    method: 'post',
    data
  })
}

/**
 * 8107 Buscar Propriedades do terminal
 * @param data corpo da mensagem
 */
export function queryTerminalAttribute(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8107',
    method: 'post',
    data
  });
}

/**
 * 8201 Localização Buscar
 * @param data corpo da mensagem
 */
export function queryLocation(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8201',
    method: 'post',
    data
  });
}

/**
 * 8202 Rastreamento temporário
 * @param data corpo da mensagem
 */
export function tempLocationTrack(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8202',
    method: 'post',
    data
  });
}

/**
 * 8203 Confirmar alarme manualmente
 * @param data corpo da mensagem
 */
export function confirmAlarm(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8203',
    method: 'post',
    data
  });
}

/**
 * 8204 O servidor envia uma verificação de enlace ao terminal
 * @param data corpo da mensagem
 */
export function linkCheck(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8204',
    method: 'post',
    data
  });
}

/**
 * 8300 Envio de mensagem de texto
 * @param data corpo da mensagem
 */
export function sendText(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8300',
    method: 'post',
    data
  });
}

/**
 * 8301 Configuração de eventos
 * @param data corpo da mensagem
 */
export function eventSetting(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8301',
    method: 'post',
    data
  });
}

/**
 * 8302 Enviar pergunta
 * @param data corpo da mensagem
 */
export function sendQuestion(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8302',
    method: 'post',
    data
  });
}

/**
 * 8303 Configuração do menu de informações
 * @param data corpo da mensagem
 */
export function menuSetting(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8303',
    method: 'post',
    data
  });
}

/**
 * 8304 Serviço de informações
 * @param data corpo da mensagem
 */
export function infoService(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8304',
    method: 'post',
    data
  });
}

/**
 * 8400 Retorno de chamada
 * @param data corpo da mensagem
 */
export function phoneCallback(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8400',
    method: 'post',
    data
  });
}

/**
 * 8401 Configurar agenda telefônica
 * @param data corpo da mensagem
 */
export function setPhoneBook(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8401',
    method: 'post',
    data
  });
}

/**
 * 8500 Controle do veículo
 * @param data corpo da mensagem
 */
export function vehicleControl(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8500',
    method: 'post',
    data
  });
}

/**
 * 8600 Definir área circular
 * @param data corpo da mensagem
 */
export function setCircleArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8600',
    method: 'post',
    data
  });
}

/**
 * 8601 Excluir área circular
 * @param data corpo da mensagem
 */
export function deleteCircleArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8601',
    method: 'post',
    data
  });
}

/**
 * 8602 Definir área retangular
 * @param data corpo da mensagem
 */
export function setRectArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8602',
    method: 'post',
    data
  });
}

/**
 * 8603 Excluir área retangular
 * @param data corpo da mensagem
 */
export function deleteRectArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8603',
    method: 'post',
    data
  });
}

/**
 * 8604 Definir área poligonal
 * @param data corpo da mensagem
 */
export function setPolygonArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8604',
    method: 'post',
    data
  });
}

/**
 * 8605 Excluir área poligonal
 * @param data corpo da mensagem
 */
export function deletePolygonArea(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8605',
    method: 'post',
    data
  });
}

/**
 * 8606 Definir rota
 * @param data corpo da mensagem
 */
export function setRoute(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8606',
    method: 'post',
    data
  });
}

/**
 * 8607 Excluir rota
 * @param data corpo da mensagem
 */
export function deleteRoute(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8607',
    method: 'post',
    data
  });
}

/**
 * 8608 Consultar áreas ou rotas
 * @param data corpo da mensagem
 */
export function queryAreaOrRoute(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8608',
    method: 'post',
    data
  });
}

/**
 * 8700 Comando de coleta do registrador de bordo
 * @param data corpo da mensagem
 */
export function tachographDataCollect(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8700',
    method: 'post',
    data
  });
}

/**
 * 8701 Comando de envio de parâmetros ao registrador
 * @param data corpo da mensagem
 */
export function tachographParamSend(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8701',
    method: 'post',
    data
  });
}

/**
 * 8702 solicitação dos dados do motorista
 * @param data corpo da mensagem
 */
export function reportDriverInfo(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8702',
    method: 'post',
    data
  });
}

/**
 * 8801 Comando de foto imediata
 * @param data corpo da mensagem
 */
export function cameraShoot(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8801',
    method: 'post',
    data
  });
}

/**
 * 8802 Busca de mídias armazenadas
 * @param data corpo da mensagem
 */
export function searchMultimedia(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8802',
    method: 'post',
    data
  });
}

/**
 * 8803 Upload de mídias armazenadas
 * @param data corpo da mensagem
 */
export function uploadMultimedia(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8803',
    method: 'post',
    data
  });
}

/**
 * 8804 Comando de início de gravação de áudio
 * @param data corpo da mensagem
 */
export function startRecording(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8804',
    method: 'post',
    data
  });
}

/**
 * 8805 Comando de busca e upload de uma mídia
 * @param data corpo da mensagem
 */
export function searchUploadMultimedia(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8805',
    method: 'post',
    data
  });
}

/**
 * 8108 Enviar pacote de atualização
 * @param data corpo da mensagem
 */
export function terminalUpgrade(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/8108',
    method: 'post',
    data
  });
}

/**
 * 9003 Consultar propriedades de áudio e vídeo
 * @param data corpo da mensagem
 */
export function queryTerminalAVProperties(data: any): Promise<AjaxResult<any>> {
  return request({
    url: '/jt1078/device/9003',
    method: 'post',
    data
  });
}
