import request from '@/utils/request'
import type { MenuQueryParams, SysMenu, MenuSortParams, TreeSelect, AjaxResult, RoleMenuTreeselectResult } from '@/types'

// consulta a lista de menus
export function listMenu(query?: MenuQueryParams): Promise<AjaxResult<SysMenu[]>> {
  return request({
    url: '/system/menu/list',
    method: 'get',
    params: query
  })
}

// Buscar Menu Detalhes
export function getMenu(menuId: number): Promise<AjaxResult<SysMenu>> {
  return request({
    url: '/system/menu/' + menuId,
    method: 'get'
  })
}

// consulta a árvore suspensa de menus
export function treeselect(): Promise<AjaxResult<TreeSelect[]>> {
  return request({
    url: '/system/menu/treeselect',
    method: 'get'
  })
}

// conforme o perfil ID consulta a árvore suspensa de menus
export function roleMenuTreeselect(roleId: number): Promise<RoleMenuTreeselectResult> {
  return request({
    url: '/system/menu/roleMenuTreeselect/' + roleId,
    method: 'get'
  })
}

// Novo Menu
export function addMenu(data: SysMenu): Promise<AjaxResult> {
  return request({
    url: '/system/menu',
    method: 'post',
    data: data
  })
}

// Editar menu
export function updateMenu(data: SysMenu): Promise<AjaxResult> {
  return request({
    url: '/system/menu',
    method: 'put',
    data: data
  })
}

// Salvar Menu Ordem
export function updateMenuSort(data: MenuSortParams): Promise<AjaxResult> {
  return request({
    url: '/system/menu/updateSort',
    method: 'put',
    data: data
  })
}

// Excluir Menu
export function delMenu(menuId: number): Promise<AjaxResult> {
  return request({
    url: '/system/menu/' + menuId,
    method: 'delete'
  })
}
