// consulta a lista de dispositivos
import request from "@/utils/request";
import {AjaxResult} from "@/types";

/**
 * Obter Sistema Informações
 *
 * @return
 */
export function getSystemInfo(): Promise<AjaxResult> {
    return request({
        url: '/qs/server/system/info',
        method: 'get',
    })
}

/**
 * Obter Estatísticas de dispositivos Informações
 *
 * @return
 */
export function getDeviceStatistics(): Promise<AjaxResult> {
    return request({
        url: '/qs/server/system/deviceStatist',
        method: 'get',
    })
}