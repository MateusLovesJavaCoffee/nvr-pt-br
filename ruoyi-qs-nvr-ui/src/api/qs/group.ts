import {QsGroup} from "@/types/api";
import {AjaxResult} from "@/types";
import request from "@/utils/request";

/**
 * Adicionar min grupo
 *
 * @param data
 */
export function addGroup(data: QsGroup): Promise<AjaxResult> {
    return request({
        url: '/qs/group/add',
        method: 'post',
        data: data
    })
}

/**
 * Atualizar min grupo
 *
 * @param data
 */
export function updateGroup(data: QsGroup): Promise<AjaxResult> {
    return request({
        url: '/qs/group/update',
        method: 'post',
        data: data
    })
}

/**
 * Excluir min grupo
 *
 * @param id
 */
export function deleteGroup(id: number): Promise<AjaxResult> {
    return request({
        url: '/qs/group/delete/' + id,
        method: 'delete',
    })
}

// Buscar min grupo
export function queryForGroupQuery(query): Promise<AjaxResult> {
    return request({
        url: `/qs/group/tree/query`,
        method: 'get',
        params: query
    })
}

// Buscar min grupo Nó
export function queryForGroupTree(query): Promise<AjaxResult> {
    return request({
        url: `/qs/group/tree/list`,
        method: 'get',
        params: query
    })
}

// Buscar min grupo Nó Dispositivo
export function queryGroupForDevice(): Promise<AjaxResult> {
    return request({
        url: `/qs/group/device/list`,
        method: 'get',
    })
}
