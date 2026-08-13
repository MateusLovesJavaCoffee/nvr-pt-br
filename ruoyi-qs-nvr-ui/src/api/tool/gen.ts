import request from '@/utils/request'
import type { GenQueryParams, GenTable, GenTableInfoResult, AjaxResult, TableDataInfo } from '@/types'

// Buscar Gerar dados da tabela
export function listTable(query: GenQueryParams): Promise<TableDataInfo<GenTable>> {
  return request({
    url: '/code/gen/list',
    method: 'get',
    params: query
  })
}

// Buscar db banco de dados Lista
export function listDbTable(query: GenQueryParams): Promise<TableDataInfo<GenTable>> {
  return request({
    url: '/code/gen/db/list',
    method: 'get',
    params: query
  })
}

// Buscar tabela Detalhes Informações
export function getGenTable(tableId: number): Promise<AjaxResult<GenTableInfoResult>> {
  return request({
    url: '/code/gen/' + tableId,
    method: 'get'
  })
}

// Editar código Configuração da geração
export function updateGenTable(data: GenTable): Promise<AjaxResult> {
  return request({
    url: '/code/gen',
    method: 'put',
    data: data
  })
}

// Importar tabelas
export function importTable(data: any): Promise<AjaxResult> {
  return request({
    url: '/code/gen/importTable',
    method: 'post',
    params: data
  })
}

// Ao vivo Gerar código
export function previewTable(tableId: number): Promise<AjaxResult<any>> {
  return request({
    url: '/code/gen/preview/' + tableId,
    method: 'get'
  })
}

// Excluir dados da tabela
export function delTable(tableId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/code/gen/' + tableId,
    method: 'delete'
  })
}

// Gerar código （ Caminho personalizado ）
export function genCode(tableName: string): Promise<AjaxResult> {
  return request({
    url: '/code/gen/genCode/' + tableName,
    method: 'get'
  })
}

// Sincronizar banco de dados
export function synchDb(tableName: string): Promise<AjaxResult> {
  return request({
    url: '/code/gen/synchDb/' + tableName,
    method: 'get'
  })
}

