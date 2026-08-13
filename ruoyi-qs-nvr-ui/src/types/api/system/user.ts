import type { SysRole } from './role'
import type { SysDept } from './dept'
import type { SysPost } from './post'
import type { PageDomain, AjaxResult, BaseEntity } from "../common";

/** Usuário paginação Consultar parâmetros */
export interface UserQueryParams extends PageDomain {
  /** Usuário */
  userName?: string;
  /** Telefone */
  phonenumber?: string;
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
  /** nº do departamento */
  deptId?: number;
  /** Criado em */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** Perfil autorização Usuário paginação Consultar parâmetros */
export interface AuthUserQueryParams extends UserQueryParams {
  /** Nº do perfil */
  roleId?: number;
}

/** dados do usuário */
export interface SysUser extends BaseEntity {
  /** Usuário ID */
  userId?: number;
  /** Departamento ID */
  deptId?: number;
  /** conta do usuário */
  userName?: string;
  /** Nome de exibição */
  nickName?: string;
  /** E-mail */
  email?: string;
  /** Telefone */
  phonenumber?: string;
  /** Sexo （0 Masculino 1 Feminino 2 Desconhecido ） */
  sex?: '0' | '1' | '2';
  /** Usuário foto de perfil */
  avatar?: string;
  /** Senha */
  password?: string;
  /** Conta status (0 Normal 1 inativo) */
  status?: '0' | '1';
  /** Departamento objeto */
  dept?: SysDept;
  /** Perfil objeto */
  roles?: SysRole[];
  /** Perfil grupo */
  roleIds?: number[];
  /** Cargo grupo */
  postIds?: number[];
}

/** registra Informações */
export interface SysRegister {
  /** conta do usuário */
  userName?: string;
  /** Senha */
  password?: string;
  /** Código */
  code?: string;
  /** único 1 identificador */
  uuid?: string;
}

/** Usuário detalhes Buscar resposta */
export interface UserFormDataResult extends AjaxResult {
  /** dados do usuário */
  data?: SysUser
  /** Usuário Cargo ID Lista */
  postIds?: number[]
  /** Usuário Perfil ID Lista */
  roleIds?: number[]
  /** todos Perfil Lista */
  roles: SysRole[]
  /** todos Cargo Lista */
  posts: SysPost[]
}

/** Usuário pessoa recurso dados resposta */
export interface UserProfileResult extends AjaxResult {
  /** Perfil min grupo */
  roleGroup: string
  /** Cargo min grupo */
  postGroup: string
}

/** Usuário foto de perfil Enviar resposta */
export interface UserProfileAvatarResult extends AjaxResult {
  /** foto de perfil Endereço */
  imgUrl: string
}

/** Usuário autorização Perfil resposta */
export interface UserAuthRoleResult extends AjaxResult {
  /** dados do usuário */
  user: SysUser
  /** Perfil Lista */
  roles: SysRole[]
}
