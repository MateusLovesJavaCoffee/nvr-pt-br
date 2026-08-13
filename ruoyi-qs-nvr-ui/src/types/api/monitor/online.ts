/** Online Usuário paginação Consultar parâmetros */
export interface OnlineQueryParams {
  /** Endereço de login */
  ipaddr?: string;
  /** Usuário */
  userName?: string;
}

/** Online dados do usuário */
export interface SysUserOnline {
  /** Nº da sessão */
  tokenId?: string;
  /** Nome do departamento */
  deptName?: string;
  /** Usuário */
  userName?: string;
  /** login IP */
  ipaddr?: string;
  /** Endereço de login */
  loginLocation?: string;
  /** navegador Tipo */
  browser?: string;
  /** sistema operacional */
  os?: string;
  /** Hora do login */
  loginTime?: number;
}
