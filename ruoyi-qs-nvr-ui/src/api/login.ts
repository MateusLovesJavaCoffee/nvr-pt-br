import request from '@/utils/request'
import type { SysRegister, LoginInfoResult, UserInfoResult, CaptchaInfoResult, AjaxResult } from '@/types'

// método de login
export function login(username: string, password: string, code: string, uuid: string): Promise<LoginInfoResult> {
  return request({
    url: '/auth/login',
    headers: {
      isToken: false,
      repeatSubmit: false
    },
    method: 'post',
    data: { username, password, code, uuid }
  })
}

// registra método
export function register(data: SysRegister): Promise<AjaxResult> {
  return request({
    url: '/auth/register',
    headers: {
      isToken: false
    },
    method: 'post',
    data: data
  })
}

// Atualizar método
export function refreshToken(): Promise<AjaxResult> {
  return request({
    url: '/auth/refresh',
    method: 'post'
  })
}

// Obter Usuário Detalhes Informações
export function getInfo(): Promise<UserInfoResult> {
  return request({
    url: '/system/user/getInfo',
    method: 'get'
  })
}

// Desbloquear tela
export function unlockScreen(password: string) {
  return request({
    url: '/auth/unlockscreen',
    method: 'post',
    data: { password }
  })
}

// sai sai método
export function logout(): Promise<AjaxResult> {
  return request({
    url: '/auth/logout',
    method: 'delete'
  })
}

// Obter Código
export function getCodeImg(): Promise<CaptchaInfoResult> {
  return request({
    url: '/code',
    headers: {
      isToken: false
    },
    method: 'get',
    timeout: 20000
  })
}