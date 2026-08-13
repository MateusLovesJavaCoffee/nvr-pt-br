import request from '@/utils/request'
import type { AjaxResult, TableDataInfo, RecordPlanQueryParams, ZlmRecordPlan } from '@/types'

// consulta a lista de programações de gravação
export function listRecordPlan(query: RecordPlanQueryParams): Promise<TableDataInfo<ZlmRecordPlan[]>> {
  return request({
    url: '/zlm/recordPlan/list',
    method: 'get',
    params: query
  })
}

// Buscar Programação de gravação Detalhes
export function getRecordPlan(id: number): Promise<AjaxResult<ZlmRecordPlan>> {
  return request({
    url: '/zlm/recordPlan/' + id,
    method: 'get'
  })
}

// Novo Programação de gravação
export function addRecordPlan(data: ZlmRecordPlan): Promise<AjaxResult> {
  return request({
    url: '/zlm/recordPlan',
    method: 'post',
    data: data
  })
}

// Editar programação de gravação
export function updateRecordPlan(data: ZlmRecordPlan): Promise<AjaxResult> {
  return request({
    url: '/zlm/recordPlan',
    method: 'put',
    data: data
  })
}

// Excluir Programação de gravação
export function delRecordPlan(id: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/zlm/recordPlan/' + id,
    method: 'delete'
  })
}

// alteração de status
export function changeRecordPlanStatus(id: number, status: string): Promise<AjaxResult> {
  const data = {
    id,
    status
  }
  return request({
    url: '/zlm/recordPlan/changeStatus',
    method: 'put',
    data: data
  })
}


