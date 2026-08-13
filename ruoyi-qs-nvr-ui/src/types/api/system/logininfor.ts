import type { PageDomain, BaseEntity } from "../common";

/** login Log paginação Consultar parâmetros */
export interface LogininforQueryParams extends PageDomain {
  /** Endereço de login */
  ipaddr?: string;
  /** Usuário */
  userName?: string;
  /** Status */
  status?: string;
  /** Hora do login */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** login Log */
export interface SysLogininfor extends BaseEntity {
  /** login Nº do log */
  infoId?: number;
  /** conta do usuário */
  userName?: string;
  /** Endereço de login */
  ipaddr?: string;
  /** login local Ponto */
  loginLocation?: string;
  /** navegador */
  browser?: string;
  /** sistema operacional */
  os?: string;
  /** Aviso Mensagem */
  msg?: string;
  /** Data do acesso */
  accessTime?: Date;
  /** status (0 Normal 1 falha) */
  status?: '0' | '1';
}
