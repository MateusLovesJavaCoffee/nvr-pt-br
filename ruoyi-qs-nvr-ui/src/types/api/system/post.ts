import type { PageDomain, BaseEntity } from "../common";

/** Cargo paginação Consultar parâmetros */
export interface PostQueryParams extends PageDomain {
  /** Código do cargo */
  postCode?: string;
  /** Nome do cargo */
  postName?: string;
  /** Status */
  status?: string;
}

/** Cargo Informações */
export interface SysPost extends BaseEntity {
  /** Cargo Código */
  postId?: number;
  /** Código do cargo */
  postCode?: string;
  /** Nome do cargo */
  postName?: string;
  /** Ordem */
  postSort?: number;
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
}
