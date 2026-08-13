import type { PageDomain, BaseEntity } from "../common";

/** Programação de gravação configuração paginação Consultar parâmetros */
export interface RecordPlanQueryParams extends PageDomain {
  /** Nome da programação */
  snap?: number;
  /** Ativo */
  status?: number;
}

/** Programação de gravação configuração Informações */
export interface ZlmRecordPlan extends BaseEntity {
  /** ID */
  id?: number;
  /** Nome da programação */
  snap?: string;
  /** Ativar Programado Snapshot */
  name?: string;
  /** Ativar */
  status?: string;
  /** Criado em */
  createTime?: string;
  /** Atualizado em */
  updateTime?: string;
}
