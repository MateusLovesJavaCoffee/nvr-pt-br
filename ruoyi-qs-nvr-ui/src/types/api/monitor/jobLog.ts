import type { PageDomain, BaseEntity } from "../common";

/** Programado tarefa Log paginação Consultar parâmetros */
export interface JobLogQueryParams extends PageDomain {
  /** Nome da tarefa */
  jobName?: string;
  /** Grupo da tarefa */
  jobGroup?: string;
  /** Status da execução */
  status?: string;
  /** Hora da execução */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** Programado tarefa Log */
export interface SysJobLog extends BaseEntity {
  /** tarefa Nº do log */
  jobLogId?: number;
  /** Nome da tarefa */
  jobName?: string;
  /** Grupo da tarefa */
  jobGroup?: string;
  /** Método a invocar */
  invokeTarget?: string;
  /** Log */
  jobMessage?: string;
  /** Detalhes do erro */
  exceptionInfo?: string;
  /** status (0 Normal 1 falha) */
  status?: '0' | '1';
}
