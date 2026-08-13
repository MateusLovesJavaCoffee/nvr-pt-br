import type { PageDomain, BaseEntity } from "../common";

/** Programado tarefa paginação Consultar parâmetros */
export interface JobQueryParams extends PageDomain {
  /** Nome da tarefa */
  jobName?: string;
  /** Grupo da tarefa */
  jobGroup?: string;
  /** Situação da tarefa */
  status?: string;
}

/** Programado Dados da tarefa */
export interface SysJob extends BaseEntity {
  /** Nº da tarefa */
  jobId?: number;
  /** Nome da tarefa */
  jobName?: string;
  /** Grupo da tarefa */
  jobGroup?: string;
  /** Método a invocar */
  invokeTarget?: string;
  /** Expressão cron */
  cronExpression?: string;
  /** Próxima execução */
  nextValidTime?: Date;
  /** programação política ignora */
  misfirePolicy?: '1' | '2' | '3';
  /** Execução concorrente （0 Permitir 1 Bloquear ） */
  concurrent?: '0' | '1';
  /** status (0 Normal 1 Pausar ） */
  status?: '0' | '1';
}
