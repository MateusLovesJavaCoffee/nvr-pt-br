import request from '@/utils/request'
import type { PostQueryParams, SysPost, AjaxResult, TableDataInfo } from '@/types'

// consulta a lista de cargos
export function listPost(query: PostQueryParams): Promise<TableDataInfo<SysPost[]>> {
  return request({
    url: '/system/post/list',
    method: 'get',
    params: query
  })
}

// Buscar Cargo Detalhes
export function getPost(postId: number): Promise<AjaxResult<SysPost>> {
  return request({
    url: '/system/post/' + postId,
    method: 'get'
  })
}

// Novo Cargo
export function addPost(data: SysPost): Promise<AjaxResult> {
  return request({
    url: '/system/post',
    method: 'post',
    data: data
  })
}

// Editar cargo
export function updatePost(data: SysPost): Promise<AjaxResult> {
  return request({
    url: '/system/post',
    method: 'put',
    data: data
  })
}

// Excluir Cargo
export function delPost(postId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/post/' + postId,
    method: 'delete'
  })
}
