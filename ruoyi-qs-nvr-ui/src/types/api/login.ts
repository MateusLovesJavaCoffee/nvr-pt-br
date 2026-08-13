import type { AjaxResult } from './common'
import type { SysUser } from './system/user'

// login resposta
export interface LoginInfoResult extends AjaxResult {
  /** comando placa */
  access_token: string
  /** Validade */
  expires_in: number
}

/** dados do usuário resposta */
export interface UserInfoResult extends AjaxResult {
  /** dados do usuário */
  user: SysUser
  /** Perfil dados */
  roles: string[]
  /** permissão dados */
  permissions: string[]
  /** inicial Senha define se fornece avisa Editar */
  isDefaultModifyPwd?: boolean
  /** Senha define se passou data */
  isPasswordExpired?: boolean
}

/** Código resposta */
export interface CaptchaInfoResult extends AjaxResult {
  /** Código Em cache key */
  uuid: string;
  /** Código imagem Base64 */
  img: string;
  /** ativação do captcha */
  captchaEnabled: boolean
}

/** registra Enviar Informações */
export interface RegisterForm {
  username: string
  password: string
  confirmPassword: string
  code: string
  uuid: string
}

/** login Enviar Informações */
export interface LoginForm {
  username: string
  password: string
  rememberMe?: boolean | string
  code: string
  uuid: string
}
