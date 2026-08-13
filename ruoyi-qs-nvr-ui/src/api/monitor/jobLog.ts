import request from '@/utils/request'
import type { JobLogQueryParams, SysJobLog, AjaxResult, TableDataInfo } from '@/types'

// consulta a lista de logs de execução
export function listJobLog(query: JobLogQueryParams): Promise<TableDataInfo<SysJobLog[]>> {
  return request({
    url: '/schedule/job/log/list',
    method: 'get',
    params: query
  })
}

// Excluir Log de execuções
export function delJobLog(jobLogId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/schedule/job/log/' + jobLogId,
    method: 'delete'
  })
}

// Limpar Log de execuções
export function cleanJobLog(): Promise<AjaxResult> {
  return request({
    url: '/schedule/job/log/clean',
    method: 'delete'
  })
}

