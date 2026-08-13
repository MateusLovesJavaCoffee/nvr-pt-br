import request from '@/utils/request'
import type { LogininforQueryParams, SysLogininfor, AjaxResult, TableDataInfo } from '@/types'

// consulta a lista de logs de login
export function list(query: LogininforQueryParams): Promise<TableDataInfo<SysLogininfor[]>> {
  return request({
    url: '/system/logininfor/list',
    method: 'get',
    params: query
  })
}

// Excluir login Log
export function delLogininfor(infoId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/logininfor/' + infoId,
    method: 'delete'
  })
}

// Desbloquear Usuário Resultado
export function unlockLogininfor(userName: string): Promise<AjaxResult> {
  return request({
    url: '/system/logininfor/unlock/' + userName,
    method: 'get'
  })
}

// Limpar login Log
export function cleanLogininfor(): Promise<AjaxResult> {
  return request({
    url: '/system/logininfor/clean',
    method: 'delete'
  })
}
