import type { PageDomain, BaseEntity } from "../common";

/** Parâmetro configuração paginação Consultar parâmetros */
export interface ConfigQueryParams extends PageDomain {
  /** Nome do parâmetro */
  configName?: string;
  /** Chave do parâmetro */
  configKey?: string;
  /** Do sistema */
  configType?: string;
  /** Criado em */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** Parâmetro configuração Informações */
export interface SysConfig extends BaseEntity {
  /** Parâmetro Código */
  configId?: number;
  /** Nome do parâmetro */
  configName?: string;
  /** Chave do parâmetro */
  configKey?: string;
  /** Valor do parâmetro */
  configValue?: string;
  /** Do sistema （Y Sim N não) */
  configType?: 'Y' | 'N';
}
