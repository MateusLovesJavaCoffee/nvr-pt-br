import type { PageDomain, BaseEntity, AjaxResult } from "../common";

/** Avisos paginação Consultar parâmetros */
export interface NoticeQueryParams extends PageDomain  {
  /** Título do aviso */
  noticeTitle?: string;
  /** Operador */
  createBy?: string;
  /** Tipo de aviso */
  noticeType?: string;
}

/** Avisos Informações */
export interface SysNotice extends BaseEntity {
  /** Avisos Código */
  noticeId?: number;
  /** Título do aviso */
  noticeTitle?: string;
  /** Tipo de aviso （1 Notificação 2 Avisos ） */
  noticeType?: '1' | '2';
  /** Avisos Conteúdo */
  noticeContent?: string;
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
  /** define se já lê */
  isRead: boolean;
}

export interface SysNoticeTopResult extends AjaxResult<SysNotice[]> {
  unreadCount: number
}
