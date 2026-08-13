import request from '@/utils/request'
import type { JobQueryParams, SysJob, AjaxResult, TableDataInfo } from '@/types'

// Buscar Programado agendamento de tarefas Lista
export function listJob(query: JobQueryParams): Promise<TableDataInfo<SysJob[]>> {
  return request({
    url: '/schedule/job/list',
    method: 'get',
    params: query
  })
}

// Buscar Programado agendamento de tarefas Detalhes
export function getJob(jobId: number): Promise<AjaxResult<SysJob>> {
  return request({
    url: '/schedule/job/' + jobId,
    method: 'get'
  })
}

// Novo Programado agendamento de tarefas
export function addJob(data: SysJob): Promise<AjaxResult> {
  return request({
    url: '/schedule/job',
    method: 'post',
    data: data
  })
}

// Editar Programado agendamento de tarefas
export function updateJob(data: SysJob): Promise<AjaxResult> {
  return request({
    url: '/schedule/job',
    method: 'put',
    data: data
  })
}

// Excluir Programado agendamento de tarefas
export function delJob(jobId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/schedule/job/' + jobId,
    method: 'delete'
  })
}

// alteração do status da tarefa
export function changeJobStatus(jobId: number, status: string): Promise<AjaxResult> {
  const data = {
    jobId,
    status
  }
  return request({
    url: '/schedule/job/changeStatus',
    method: 'put',
    data: data
  })
}

// Programado tarefa Executar imediatamente 1 vez
export function runJob(jobId: number, jobGroup: string): Promise<AjaxResult> {
  const data = {
    jobId,
    jobGroup
  }
  return request({
    url: '/schedule/job/run',
    method: 'put',
    data: data
  })
}
