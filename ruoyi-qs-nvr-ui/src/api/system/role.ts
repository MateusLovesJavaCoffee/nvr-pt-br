import request from '@/utils/request'
import type { RoleQueryParams, AuthUserQueryParams, SysRole, SysUser, SysUserRole, AuthUserSelectParams, AjaxResult, RoleDeptTreeResult, TableDataInfo } from '@/types'

// Buscar Perfil Lista
export function listRole(query: RoleQueryParams): Promise<TableDataInfo<SysRole[]>> {
  return request({
    url: '/system/role/list',
    method: 'get',
    params: query
  })
}

// Buscar Perfil Detalhes
export function getRole(roleId: number): Promise<AjaxResult<SysRole>> {
  return request({
    url: '/system/role/' + roleId,
    method: 'get'
  })
}

// Novo Perfil
export function addRole(data: SysRole): Promise<AjaxResult> {
  return request({
    url: '/system/role',
    method: 'post',
    data: data
  })
}

// Editar perfil
export function updateRole(data: SysRole): Promise<AjaxResult> {
  return request({
    url: '/system/role',
    method: 'put',
    data: data
  })
}

// Perfil Escopo de dados
export function dataScope(data: SysRole): Promise<AjaxResult> {
  return request({
    url: '/system/role/dataScope',
    method: 'put',
    data: data
  })
}

// Situação Editar
export function changeRoleStatus(roleId: number, status: string): Promise<AjaxResult> {
  const data = {
    roleId,
    status
  }
  return request({
    url: '/system/role/changeStatus',
    method: 'put',
    data: data
  })
}

// Excluir Perfil
export function delRole(roleId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/role/' + roleId,
    method: 'delete'
  })
}

// Buscar Perfil já autorização Usuário Lista
export function allocatedUserList(query: AuthUserQueryParams): Promise<TableDataInfo<SysUser[]>> {
  return request({
    url: '/system/role/authUser/allocatedList',
    method: 'get',
    params: query
  })
}

// Buscar Perfil não autorização Usuário Lista
export function unallocatedUserList(query: AuthUserQueryParams): Promise<TableDataInfo<SysUser[]>> {
  return request({
    url: '/system/role/authUser/unallocatedList',
    method: 'get',
    params: query
  })
}

// Cancelar Usuário autorização Perfil
export function authUserCancel(data: SysUserRole): Promise<AjaxResult> {
  return request({
    url: '/system/role/authUser/cancel',
    method: 'put',
    data: data
  })
}

// lote quantidade Cancelar Usuário autorização Perfil
export function authUserCancelAll(data: AuthUserSelectParams): Promise<AjaxResult> {
  return request({
    url: '/system/role/authUser/cancelAll',
    method: 'put',
    params: data
  })
}

// autorização Usuário Selecionar
export function authUserSelectAll(data: AuthUserSelectParams): Promise<AjaxResult> {
  return request({
    url: '/system/role/authUser/selectAll',
    method: 'put',
    params: data
  })
}

// consulta a árvore de departamentos pelo ID do perfil
export function deptTreeSelect(roleId: number): Promise<RoleDeptTreeResult> {
  return request({
    url: '/system/role/deptTree/' + roleId,
    method: 'get'
  })
}
