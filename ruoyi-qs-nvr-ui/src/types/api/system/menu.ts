import type { BaseEntity, AjaxResult, TreeSelect } from "../common";

/** Menu Consultar parâmetros */
export interface MenuQueryParams {
  /** Nome do menu */
  menuName?: string;
  /** Status */
  status?: string;
}

/** Menu Informações */
export interface SysMenu extends BaseEntity {
  /** Menu Código */
  menuId?: number;
  /** pai Menu ID */
  parentId?: number;
  /** Nome do menu */
  menuName?: string;
  /** Ordem de exibição */
  orderNum?: number;
  /** Caminho da rota */
  path?: string;
  /** Caminho do componente */
  component?: string;
  /** Parâmetros da rota */
  query?: string;
  /** Nome da rota */
  routeName?: string;
  /** Chave de permissão texto */
  perms?: string;
  /** Ícone do menu */
  icon?: string;
  /** define se é Link externo （0 Sim 1 não) */
  isFrame?: '0' | '1';
  /** Manter em cache （0 Em cache 1 Sem cache ） */
  isCache?: '0' | '1';
  /** tipo (M Pasta C Menu F Botão ） */
  menuType?: 'M' | 'C' | 'F';
  /** Exibição （0 Exibir 1 Oculto ） */
  visible?: '0' | '1';
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
}

export interface RoleMenuTreeselectResult extends AjaxResult {
  /** Selecionado Menu ID Lista */
  checkedKeys: number[]
  /** Menu árvore resultado monta */
  menus: TreeSelect[]
}
