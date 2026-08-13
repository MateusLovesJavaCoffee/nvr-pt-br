import type { BaseEntity } from "../common";

/** Departamento Consultar parâmetros */
export interface DeptQueryParams {
  /** Nome do departamento */
  deptName?: string;
  /** Status */
  status?: string;
}

/** Salvar Departamento Ordem Parâmetro */
export interface DeptSortParams {
  deptIds: string
  orderNums: string
}

/** Departamento Informações */
export interface SysDept extends BaseEntity {
  /** nº do departamento */
  deptId?: number;
  /** pai Departamento ID */
  parentId?: number;
  /** ancestral nível Lista */
  ancestors?: string;
  /** Nome do departamento */
  deptName?: string;
  /** Ordem de exibição */
  orderNum?: number;
  /** Responsável */
  leader?: string;
  /** Telefone */
  phone?: string;
  /** E-mail */
  email?: string;
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
  /** filho Departamento */
  children?: SysDept[];
}
