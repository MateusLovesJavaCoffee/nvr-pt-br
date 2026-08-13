import request from '@/utils/request'
import type { OnlineQueryParams, SysUserOnline, AjaxResult, TableDataInfo } from '@/types'

// Buscar Online Usuário Lista
export function list(query: OnlineQueryParams): Promise<TableDataInfo<SysUserOnline[]>> {
  return request({
    url: '/system/online/list',
    method: 'get',
    params: query
  })
}

// Desconectar Usuário
export function forceLogout(tokenId: string): Promise<AjaxResult> {
  return request({
    url: '/system/online/' + tokenId,
    method: 'delete'
  })
}
