import request from '@/utils/request'
import type {AjaxResult, CloudRecordQueryParams, TableDataInfo, ZlmCloudRecord} from '@/types'

// Buscar Gravação em nuvem Lista （ paginação ）
export function listCloudRecord(query: CloudRecordQueryParams): Promise<TableDataInfo<ZlmCloudRecord[]>> {
    return request({
        url: '/zlm/cloudRecord/list',
        method: 'get',
        params: query
    })
}

// Buscar Gravação em nuvem Lista （ não paginação ）
export function listAllCloudRecord(query: CloudRecordQueryParams): Promise<AjaxResult<ZlmCloudRecord[]>> {
    return request({
        url: '/zlm/cloudRecord/allList',
        method: 'get',
        params: query
    })
}


// Buscar Gravação em nuvem Detalhes
export function getCloudRecord(id: number): Promise<AjaxResult<ZlmCloudRecord>> {
    return request({
        url: '/zlm/cloudRecord/' + id,
        method: 'get'
    })
}

// Excluir Gravação em nuvem
export function delCloudRecord(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/zlm/cloudRecord/' + id,
        method: 'delete'
    })
}

// Reproduzir Gravação em nuvem
export function loadRecord(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/zlm/cloudRecord/loadRecord/' + id,
        method: 'get'
    })
}

// encerra o stream do arquivo e monta o endereço de reprodução
export function closeStreams(id: number | number[]): Promise<AjaxResult> {
    return request({
        url: '/zlm/cloudRecord/closeStreams/' + id,
        method: 'get'
    })
}

// posiciona na gravação Reproduzir e controla posiciona define
export function seekCloudRecord(query: any): Promise<AjaxResult> {
    return request({
        url: '/zlm/cloudRecord/seek',
        method: 'get',
        params: query
    })
}

// Configurações Reprodução de gravações Velocidade
export function setCloudRecordSpeed(query: any): Promise<AjaxResult> {
    return request({
        url: '/zlm/cloudRecord/speed',
        method: 'get',
        params: query
    })
}