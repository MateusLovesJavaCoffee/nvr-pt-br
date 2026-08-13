import request from '@/utils/request'
import type { NoticeQueryParams, SysNotice, SysNoticeTopResult, AjaxResult, TableDataInfo } from '@/types'

// Buscar Avisos Lista
export function listNotice(query: NoticeQueryParams): Promise<TableDataInfo<SysNotice[]>> {
  return request({
    url: '/system/notice/list',
    method: 'get',
    params: query
  })
}

// Buscar Avisos Detalhes
export function getNotice(noticeId: number): Promise<AjaxResult<SysNotice>> {
  return request({
    url: '/system/notice/' + noticeId,
    method: 'get'
  })
}

// Novo Avisos
export function addNotice(data: SysNotice): Promise<AjaxResult> {
  return request({
    url: '/system/notice',
    method: 'post',
    data: data
  })
}

// Editar aviso
export function updateNotice(data: SysNotice): Promise<AjaxResult> {
  return request({
    url: '/system/notice',
    method: 'put',
    data: data
  })
}

// Excluir Avisos
export function delNotice(noticeId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/notice/' + noticeId,
    method: 'delete'
  })
}

// Início topo Avisos Lista （ carrega já lê Status ）
export function listNoticeTop(): Promise<SysNoticeTopResult> {
  return request({
    url: '/system/notice/listTop',
    method: 'get'
  })
}

// rótulo registra Avisos já lê
export function markNoticeRead(noticeId: number): Promise<AjaxResult> {
  return request({
    url: '/system/notice/markRead',
    method: 'post',
    params: { noticeId }
  })
}

// lote quantidade rótulo registra já lê
export function markNoticeReadAll(ids: string): Promise<AjaxResult> {
  return request({
    url: '/system/notice/markReadAll',
    method: 'post',
    params: { ids }
  })
}
