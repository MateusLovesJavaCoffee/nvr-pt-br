import request from '@/utils/request'
import type {AjaxResult, TableDataInfo} from '@/types'
import type {QsDeviceAlarm, AlarmQueryParams} from '@/types/api/qs/alarm'

// Buscar Dispositivo alarme Lista
export function listAlarm(query: AlarmQueryParams): Promise<TableDataInfo<QsDeviceAlarm[]>> {
    return request({
        url: '/qs/alarm/list',
        method: 'get',
        params: query
    })
}

// Buscar Dispositivo alarme Detalhes
export function getAlarm(id: number): Promise<AjaxResult<QsDeviceAlarm>> {
    return request({
        url: '/qs/alarm/' + id,
        method: 'get'
    })
}

// Editar Dispositivo alarme
export function updateAlarm(data: QsDeviceAlarm): Promise<AjaxResult> {
    return request({
        url: '/qs/alarm',
        method: 'put',
        data: data
    })
}

// Excluir Dispositivo alarme
export function delAlarm(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/qs/alarm/' + id,
        method: 'delete'
    })
}

// Exportar Dispositivo alarme
export function exportAlarm(query: AlarmQueryParams): Promise<AjaxResult> {
    return request({
        url: '/qs/alarm/export',
        method: 'get',
        params: query
    })
}

// Tratar em lote Dispositivo alarme
export function batchHandleAlarm(data: QsDeviceAlarm): Promise<AjaxResult> {
    console.log('=== Tratamento em lote de alarmes API ===')
    console.log('Dados enviados:', data)
    return request({
        url: '/qs/alarm/batchHandle',
        method: 'put',
        data: data
    })
}
