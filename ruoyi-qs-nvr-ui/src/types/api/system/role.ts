import type { PageDomain, BaseEntity, AjaxResult, TreeSelect } from "../common";

/** Perfil paginação Consultar parâmetros */
export interface RoleQueryParams extends PageDomain {
  /** Nome do perfil */
  roleName?: string;
  /** permissões do perfil */
  roleKey?: string;
  /** Status */
  status?: string;
  /** Criado em */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** lote quantidade autorização Usuário Parâmetro */
export interface AuthUserSelectParams {
  roleId: number;
  userIds: number[];
}

/** Usuário e Perfil Relacionamento */
export interface SysUserRole {
  /** Nº do usuário */
  userId?: number;
  /** Nº do perfil */
  roleId: number;
}

/** Usuário e vários Perfil Relacionamento */
export interface SysUserRoles {
  /** Nº do usuário */
  userId?: number;
  /** Nº do perfil grupo */
  roleIds?: number[];
}


/** Dados do perfil */
export interface SysRole extends BaseEntity {
  /** Nº do perfil */
  roleId?: number;
  /** Nome do perfil */
  roleName?: string;
  /** permissões do perfil */
  roleKey?: string;
  /** Perfil Ordem  */
  roleSort?: number;
  /** dados faixa （1： todos Escopo de dados ；2： personalizado Escopo de dados ；3： Somente o departamento ；4： Departamento e subordinados ；5： Somente os próprios dados ） */
  dataScope?: '1' | '2' | '3' | '4' | '5';
  /** Menu árvore Selecionar item(ns) define se Vincular Exibir */
  menuCheckStrictly?: boolean;
  /** Departamento árvore Selecionar item(ns) define se Vincular Exibir */
  deptCheckStrictly?: boolean;
  /** permissões do perfil */
  menuIds?: number[];
  /** permissões do perfil */
  deptIds?: number[];
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
}

/** Perfil Departamento árvore resposta */
export interface RoleDeptTreeResult extends AjaxResult {
  /** seleciona Departamento ID */
  checkedKeys: number[]
  /** Departamento árvore Lista */
  depts: TreeSelect[]
}
