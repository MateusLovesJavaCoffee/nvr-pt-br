import type { PageDomain, BaseEntity } from "../common";

/** Programação de gravação gerenciamento Configuração do dispositivo paginação Consultar parâmetros */
export interface RecordPlanItemQueryParams extends PageDomain {
  /** ${column.columnComment} */
  start?: number;
  /** ${column.columnComment} */
  stop?: number;
  /** ${column.columnComment} */
  weekDay?: number;
  /** ${column.columnComment} */
  planId?: number;
}

/** Programação de gravação gerenciamento informações de configuração do dispositivo */
export interface ZlmRecordPlanItem extends BaseEntity {
  /** ${column.columnComment} */
  id?: number;
  /** ${column.columnComment} */
  start?: number;
  /** ${column.columnComment} */
  stop?: number;
  /** ${column.columnComment} */
  weekDay?: number;
  /** ${column.columnComment} */
  planId?: number;
}
