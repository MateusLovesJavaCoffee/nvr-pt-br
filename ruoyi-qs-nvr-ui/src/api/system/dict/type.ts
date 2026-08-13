import request from '@/utils/request'
import type { DictTypeQueryParams, SysDictType, AjaxResult, TableDataInfo } from '@/types'

// consulta a lista de tipos de dicionário
export function listType(query: DictTypeQueryParams): Promise<TableDataInfo<SysDictType[]>> {
  return request({
    url: '/system/dict/type/list',
    method: 'get',
    params: query
  })
}

// Buscar Tipo de dicionário Detalhes
export function getType(dictId: number): Promise<AjaxResult<SysDictType>> {
  return request({
    url: '/system/dict/type/' + dictId,
    method: 'get'
  })
}

// Novo Tipo de dicionário
export function addType(data: SysDictType): Promise<AjaxResult> {
  return request({
    url: '/system/dict/type',
    method: 'post',
    data: data
  })
}

// Editar tipo de dicionário
export function updateType(data: SysDictType): Promise<AjaxResult> {
  return request({
    url: '/system/dict/type',
    method: 'put',
    data: data
  })
}

// Excluir Tipo de dicionário
export function delType(dictId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/dict/type/' + dictId,
    method: 'delete'
  })
}

// Atualizar dicionário Em cache
export function refreshCache(): Promise<AjaxResult> {
  return request({
    url: '/system/dict/type/refreshCache',
    method: 'delete'
  })
}

// Obter dicionário Selecionar campo Lista
export function optionselect(): Promise<AjaxResult<SysDictType[]>> {
  return request({
    url: '/system/dict/type/optionselect',
    method: 'get'
  })
}
