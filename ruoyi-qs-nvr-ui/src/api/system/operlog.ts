import request from '@/utils/request'
import type { OperlogQueryParams, SysOperLog, AjaxResult, TableDataInfo } from '@/types'

// Buscar Ações Log Lista
export function list(query: OperlogQueryParams): Promise<TableDataInfo<SysOperLog[]>> {
  return request({
    url: '/system/operlog/list',
    method: 'get',
    params: query
  })
}

// Excluir Ações Log
export function delOperlog(operId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/operlog/' + operId,
    method: 'delete'
  })
}

// Limpar Ações Log
export function cleanOperlog(): Promise<AjaxResult> {
  return request({
    url: '/system/operlog/clean',
    method: 'delete'
  })
}
