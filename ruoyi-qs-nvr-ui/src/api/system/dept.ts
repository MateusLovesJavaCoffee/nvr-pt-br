import request from '@/utils/request'
import type { DeptQueryParams, SysDept, DeptSortParams, AjaxResult } from '@/types'

// consulta a lista de departamentos
export function listDept(query?: DeptQueryParams): Promise<AjaxResult<SysDept[]>> {
  return request({
    url: '/system/dept/list',
    method: 'get',
    params: query
  })
}

// consulta a lista de departamentos （ ordena remove Nó ）
export function listDeptExcludeChild(deptId: number): Promise<AjaxResult<SysDept[]>> {
  return request({
    url: '/system/dept/list/exclude/' + deptId,
    method: 'get'
  })
}

// Buscar Departamento Detalhes
export function getDept(deptId: number): Promise<AjaxResult<SysDept>> {
  return request({
    url: '/system/dept/' + deptId,
    method: 'get'
  })
}

// Novo Departamento
export function addDept(data: SysDept): Promise<AjaxResult> {
  return request({
    url: '/system/dept',
    method: 'post',
    data: data
  })
}

// Editar departamento
export function updateDept(data: SysDept): Promise<AjaxResult> {
  return request({
    url: '/system/dept',
    method: 'put',
    data: data
  })
}

// Salvar Departamento Ordem
export function updateDeptSort(data: DeptSortParams): Promise<AjaxResult> {
  return request({
    url: '/system/dept/updateSort',
    method: 'put',
    data: data
  })
}

// Excluir Departamento
export function delDept(deptId: number): Promise<AjaxResult> {
  return request({
    url: '/system/dept/' + deptId,
    method: 'delete'
  })
}
