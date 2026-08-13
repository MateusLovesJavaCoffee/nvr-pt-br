import request from '@/utils/request'
import { parseStrEmpty } from "@/utils/ruoyi"
import type { UserQueryParams, UserFormDataResult, UserProfileResult, UserAuthRoleResult, UserProfileAvatarResult, SysUser, SysUserRole, SysUserRoles, AjaxResult, TableDataInfo, TreeSelect } from '@/types'

// consulta a lista de usuários
export function listUser(query: UserQueryParams): Promise<TableDataInfo<SysUser[]>> {
  return request({
    url: '/system/user/list',
    method: 'get',
    params: query
  })
}

// Buscar Usuário Detalhes
export function getUser(userId?: number): Promise<UserFormDataResult> {
  return request({
    url: '/system/user/' + parseStrEmpty(userId),
    method: 'get'
  })
}

// Novo Usuário
export function addUser(data: SysUser): Promise<AjaxResult> {
  return request({
    url: '/system/user',
    method: 'post',
    data: data
  })
}

// Editar usuário
export function updateUser(data: SysUser): Promise<AjaxResult> {
  return request({
    url: '/system/user',
    method: 'put',
    data: data
  })
}

// Excluir Usuário
export function delUser(userId: number | number[]): Promise<AjaxResult> {
  return request({
    url: '/system/user/' + userId,
    method: 'delete'
  })
}

// redefinição da senha do usuário
export function resetUserPwd(userId: number, password: string): Promise<AjaxResult> {
  const data = {
    userId,
    password
  }
  return request({
    url: '/system/user/resetPwd',
    method: 'put',
    data: data
  })
}

// Situação Editar
export function changeUserStatus(userId: number, status: string): Promise<AjaxResult> {
  const data = {
    userId,
    status
  }
  return request({
    url: '/system/user/changeStatus',
    method: 'put',
    data: data
  })
}

// Buscar Usuário Dados pessoais
export function getUserProfile(): Promise<UserProfileResult> {
  return request({
    url: '/system/user/profile',
    method: 'get'
  })
}

// Editar usuário Dados pessoais
export function updateUserProfile(data: SysUser): Promise<AjaxResult> {
  return request({
    url: '/system/user/profile',
    method: 'put',
    data: data
  })
}

// redefinição da senha do usuário
export function updateUserPwd(oldPassword: string, newPassword: string): Promise<AjaxResult> {
  const data = {
    oldPassword,
    newPassword
  }
  return request({
    url: '/system/user/profile/updatePwd',
    method: 'put',
    data: data
  })
}

// Usuário foto de perfil Enviar
export function uploadAvatar(file: FormData | File): Promise<UserProfileAvatarResult> {
  return request({
    url: '/system/user/profile/avatar',
    method: 'post',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    data: file
  })
}

// Buscar autorização Perfil
export function getAuthRole(userId: number): Promise<UserAuthRoleResult> {
  return request({
    url: '/system/user/authRole/' + userId,
    method: 'get'
  })
}

// Salvar autorização Perfil
export function updateAuthRole(data: SysUserRoles): Promise<AjaxResult> {
  return request({
    url: '/system/user/authRole',
    method: 'put',
    params: data
  })
}

// consulta a árvore suspensa de departamentos
export function deptTreeSelect(): Promise<AjaxResult<TreeSelect>> {
  return request({
    url: '/system/user/deptTree',
    method: 'get'
  })
}
