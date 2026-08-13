import request from '@/utils/request'
import type { DictDataQueryParams, SysDictData, AjaxResult, TableDataInfo } from '@/types'

// Buscar Itens do dicionário Lista
export function listData(query: DictDataQueryParams): Promise<TableDataInfo<SysDictData[]>> {
  return request({
    url: '/system/dict/data/list',
    method: 'get',
    params: query
  })
}

// Buscar Itens do dicionário Detalhes
export function getData(dictCode: number): Promise<AjaxResult<SysDictData>> {
  return request({
    url: '/system/dict/data/' + dictCode,
    method: 'get'
  })
}

// conforme Tipo de dicionário Buscar Itens do dicionário Informações
export function getDicts(dictType: string): Promise<AjaxResult<SysDictData[]>> {
  return request({
    url: '/system/dict/data/type/' + dictType,
    method: 'get'
  })
}

// Novo Itens do dicionário
export function addData(data: SysDictData): Promise<AjaxResult> {
  return request({
    url: '/system/dict/data',
    method: 'post',
    data: data
  })
}

// Editar item do dicionário
export function updateData(data: SysDictData): Promise<AjaxResult> {
  return request({
    url: '/system/dict/data',
    method: 'put',
    data: data
  })
}

// Excluir Itens do dicionário
export function delData(dictCode: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/dict/data/' + dictCode,
    method: 'delete'
  })
}
