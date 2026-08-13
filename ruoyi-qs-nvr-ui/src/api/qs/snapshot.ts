import request from '@/utils/request'
import type {AjaxResult, TableDataInfo} from '@/types'
import type {QsDeviceSnapshot, SnapshotQueryParams} from '@/types/api/qs/snapshot'

// Buscar Dispositivo Lista de snapshots
export function listSnapshot(query: SnapshotQueryParams): Promise<TableDataInfo<QsDeviceSnapshot[]>> {
    return request({
        url: '/qs/snapshot/list',
        method: 'get',
        params: query
    })
}

// Buscar Dispositivo Snapshot Detalhes
export function getSnapshot(id: number): Promise<AjaxResult<QsDeviceSnapshot>> {
    return request({
        url: '/qs/snapshot/' + id,
        method: 'get'
    })
}

// Excluir Dispositivo Snapshot
export function delSnapshot(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/qs/snapshot/' + id,
        method: 'delete'
    })
}

// Exportar Dispositivo Snapshot
export function exportSnapshot(query: SnapshotQueryParams): Promise<AjaxResult> {
    return request({
        url: '/qs/snapshot/export',
        method: 'get',
        params: query
    })
}

// de Stream Snapshot e Salvar
export function captureFromStream(data: {
    deviceId: number;
    app: string;
    stream: string;
    snapshotType?: string;
}): Promise<AjaxResult<QsDeviceSnapshot>> {
    return request({
        url: '/qs/snapshot/captureFromStream',
        method: 'post',
        params: data
    })
}