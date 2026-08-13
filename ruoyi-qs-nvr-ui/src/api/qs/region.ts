import {AjaxResult} from "@/types";
import request from "@/utils/request";
import {QsRegion} from "@/types/api";

/**
 * Adicionar área
 *
 * @param data
 */
export function addRegion(data: QsRegion): Promise<AjaxResult> {
    return request({
        url: '/qs/region/add',
        method: 'post',
        data: data
    })
}

/**
 * Atualizar Área
 *
 * @param data
 */
export function updateRegion(data: QsRegion): Promise<AjaxResult> {
    return request({
        url: '/qs/region/update',
        method: 'post',
        data: data
    })
}

/**
 * Excluir Área
 *
 * @param id
 */
export function deleteRegion(id: number): Promise<AjaxResult> {
    return request({
        url: '/qs/region/delete/' + id,
        method: 'delete',
    })
}

/**
 * Buscar Área Nó
 *
 * @param id
 */
export function queryForRegionTree(query: any): Promise<AjaxResult> {
    return request({
        url: '/qs/region/tree/list',
        method: 'get',
        params: query
    })
}

/**
 * consulta os dispositivos do nó da região
 *
 * @param id
 */
export function queryRegionForDevice(): Promise<AjaxResult> {
    return request({
        url: '/qs/region/device/list',
        method: 'get',
    })
}

/**
 * consulta os dispositivos do nó da região
 *
 * @param id
 */
export function queryForRegionQuery(query): Promise<AjaxResult<QsRegion[]>> {
    return request({
        url: '/qs/region/tree/query',
        method: 'get',
        params: query
    })
}

/**
 * Obter pertence a Região abaixo Região
 *
 * @param parent
 */
export function getAllChild(parent: String): Promise<AjaxResult<QsRegion[]>> {
    return request({
        url: '/qs/region/base/child/list',
        method: 'get',
        params: parent
    })
}
