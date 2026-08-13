import request from '@/utils/request'
import type { ConfigQueryParams, SysConfig, AjaxResult, TableDataInfo } from '@/types'

// Consultar parâmetros Lista
export function listConfig(query: ConfigQueryParams): Promise<TableDataInfo<SysConfig[]>> {
  return request({
    url: '/system/config/list',
    method: 'get',
    params: query
  })
}

// Consultar parâmetros Detalhes
export function getConfig(configId: number): Promise<AjaxResult<SysConfig>> {
  return request({
    url: '/system/config/' + configId,
    method: 'get'
  })
}

// conforme Chave do parâmetro Consultar parâmetros valor
export function getConfigKey(configKey: string): Promise<AjaxResult> {
  return request({
    url: '/system/config/configKey/' + configKey,
    method: 'get'
  })
}

// Novo Parâmetro configuração
export function addConfig(data: SysConfig): Promise<AjaxResult> {
  return request({
    url: '/system/config',
    method: 'post',
    data: data
  })
}

// Editar parâmetro configuração
export function updateConfig(data: SysConfig): Promise<AjaxResult> {
  return request({
    url: '/system/config',
    method: 'put',
    data: data
  })
}

// Excluir Parâmetro configuração
export function delConfig(configId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/config/' + configId,
    method: 'delete'
  })
}

// Atualizar Parâmetro Em cache
export function refreshCache(): Promise<AjaxResult> {
  return request({
    url: '/system/config/refreshCache',
    method: 'delete'
  })
}
