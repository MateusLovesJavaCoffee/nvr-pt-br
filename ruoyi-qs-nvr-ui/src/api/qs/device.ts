import request from '@/utils/request'
import type {AjaxResult, DeviceQueryParams, QsDevice, TableDataInfo} from '@/types'
import {RecordPlanParam} from "@/types/api";

// consulta a lista de dispositivos
export function listDevice(query: DeviceQueryParams): Promise<TableDataInfo<QsDevice[]>> {
    return request({
        url: '/qs/device/list',
        method: 'get',
        params: query
    })
}

// conforme região administrativa Obter Vídeo monitoramento Lista de dispositivos
export function queryListByCivilCode(query: DeviceQueryParams): Promise<TableDataInfo<QsDevice[]>> {
    return request({
        url: '/qs/device/queryListByCivilCode',
        method: 'get',
        params: query
    })
}

// Buscar Vídeo monitoramento Dispositivo Detalhes
export function getDevice(id: number): Promise<AjaxResult<QsDevice>> {
    return request({
        url: '/qs/device/' + id,
        method: 'get'
    })
}

// Novo Vídeo monitoramento Dispositivo
export function addDevice(data: QsDevice): Promise<AjaxResult> {
    return request({
        url: '/qs/device',
        method: 'post',
        data: data
    })
}

// Editar dispositivo
export function updateDevice(data: QsDevice): Promise<AjaxResult> {
    return request({
        url: '/qs/device',
        method: 'put',
        data: data
    })
}

// Excluir Vídeo monitoramento Dispositivo
export function delDevice(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/qs/device/' + id,
        method: 'delete'
    })
}


// alteração de status
export function changeDeviceStatus(id: number, status: string): Promise<AjaxResult> {
    const data = {
        id,
        status
    }
    return request({
        url: '/qs/device/changeStatus',
        method: 'put',
        data: data
    })
}

// Obter local mp4 Snapshot
export function getVideoSnapshot(id: number) {
    return request({
        url: '/qs/device/getVideoSnapshot/' + id,
        method: 'put'
    })
}

// Obter programação registra correspondente Vídeo monitoramento Dispositivo
export function listPlanRecord(query: QsDevice): Promise<TableDataInfo<QsDevice[]>> {
    return request({
        url: '/qs/device/listPlanRecord',
        method: 'get',
        params: query
    })
}

// Dispositivo Vincular Gravar programação
export function link(data: RecordPlanParam): Promise<AjaxResult> {
    return request({
        url: '/qs/device/link',
        method: 'post',
        data: data
    })
}

// Adicionar Região Dispositivo
export function addDeviceToRegion(data): Promise<AjaxResult> {
    return request({
        url: `/qs/device/region/add`,
        method: 'post',
        data: data
    })
}

// Excluir Região Dispositivo
export function deleteDeviceToRegion(data): Promise<AjaxResult> {
    return request({
        url: `/qs/device/region/delete`,
        method: 'post',
        data: data
    })
}

// existe Região mas não pode ser montado Lista de dispositivos
export function getUnusualCivilCodeList(query): Promise<TableDataInfo<QsDevice[]>> {
    return request({
        url: `/qs/device/civilCode/unusual/list`,
        method: 'get',
        params: query
    })
}

// Limpar existe Região mas não pode ser montado Lista de dispositivos
export function clearDeviceCivilCode(data): Promise<AjaxResult> {
    return request({
        url: `/qs/device/civilCode/unusual/clear`,
        method: 'post',
        data: data
    })
}

// obtém a lista de códigos
export function getNetworkIdentificationTypeList(): Promise<AjaxResult> {
    return request({
        url: `/qs/device/network/identification/list`,
        method: 'get',
    })
}

// obtém a lista de códigos
export function getDeviceTypeList(): Promise<AjaxResult> {
    return request({
        url: `/qs/device/type/list`,
        method: 'get',
    })
}

// Obter Código do setor Lista
export function getIndustryCodeList() {
    return request({
        url: `/qs/device/industry/list`,
        method: 'get',
    })
}

// conforme ParentId Obter Lista de dispositivos
export function queryListByParentId(query): Promise<TableDataInfo<QsDevice[]>> {
    return request({
        url: `/qs/device/parent/list`,
        method: 'get',
        params: query
    })
}

// Adicionar Grupo Informações do dispositivo
export function addDeviceIdToGroup(data): Promise<AjaxResult> {
    return request({
        url: `/qs/device/group/add`,
        method: 'post',
        data: data
    })
}

// Excluir Grupo Dispositivo
export function deleteDeviceToGroup(data): Promise<AjaxResult> {
    return request({
        url: `/qs/device/group/delete`,
        method: 'post',
        data: data
    })
}

// existe nó pai Código mas não pode ser montado Lista de dispositivos
export function queryListByParentForUnusual(query) {
    return request({
        url: `/qs/device/parent/unusual/list`,
        method: 'get',
        params: query
    })
}

// Limpar existe min grupo Nó mas não pode ser montado Lista de dispositivos
export function clearDeviceParent(data) {
    return request({
        url: `/qs/device/parent/unusual/clear`,
        method: 'post',
        data: data
    })
}

// inicia o controle PTZ
export function startPtz(id: number, direction: string, controlSpeed: number): Promise<AjaxResult> {
    return request({
        url: `/qs/device/startPtz/${id}`,
        method: 'get',
        params: {
            direction,
            controlSpeed
        }
    })
}

// fim Controle PTZ
export function endPtz(id: number, direction: string, controlSpeed: number): Promise<AjaxResult> {
    return request({
        url: `/qs/device/endPtz/${id}`,
        method: 'get',
        params: {
            direction,
            controlSpeed
        }
    })
}

// Obter Preset Lista
export function getPresetList(id: number, channelId?: number): Promise<AjaxResult> {
  return request({
    url: `/qs/device/preset/list/${id}`,
    method: 'get',
    params: { channelId }
  })
}

// Salvar preset
export function setPreset(id: number, channelId?: number, presetIndex?: number, presetName?: string): Promise<AjaxResult> {
  return request({
    url: `/qs/device/preset/set/${id}`,
    method: 'get',
    params: { channelId, presetIndex, presetName }
  })
}

// chama o preset
export function gotoPreset(id: number, channelId?: number, presetIndex?: number, speed?: number): Promise<AjaxResult> {
  return request({
    url: `/qs/device/preset/goto/${id}`,
    method: 'get',
    params: { channelId, presetIndex, speed }
  })
}

// exclui o preset
export function deletePreset(id: number, channelId?: number, presetIndex?: number): Promise<AjaxResult> {
  return request({
    url: `/qs/device/preset/delete/${id}`,
    method: 'get',
    params: { channelId, presetIndex }
  })
}

// controle de iluminação
export function controlLight(id: number, channelId?: number, isOn?: boolean): Promise<AjaxResult> {
  return request({
    url: `/qs/device/light/${id}`,
    method: 'get',
    params: { channelId, isOn }
  })
}

// controle do limpador
export function controlWiper(id: number, channelId?: number, isOn?: boolean): Promise<AjaxResult> {
  return request({
    url: `/qs/device/wiper/${id}`,
    method: 'get',
    params: { channelId, isOn }
  })
}
