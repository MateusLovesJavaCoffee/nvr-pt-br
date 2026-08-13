import type { PageDomain, BaseEntity } from "../common";

/** dicionário paginação Consultar parâmetros */
export interface DictTypeQueryParams extends PageDomain {
  /** Nome do dicionário */
  dictName?: string;
  /** Tipo de dicionário */
  dictType?: string;
  /** Status */
  status?: string;
  /** Criado em */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** Itens do dicionário Consultar parâmetros */
export interface DictDataQueryParams extends PageDomain {
  /** Nome do dicionário */
  dictName?: string;
  /** Rótulo */
  dictLabel?: string;
  /** Status */
  status?: string;
}

/** Tipo de dicionário Informações */
export interface SysDictType extends BaseEntity {
  /** dicionário Código */
  dictId?: number;
  /** Nome do dicionário */
  dictName?: string;
  /** Tipo de dicionário */
  dictType?: string;
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
}

/** Itens do dicionário Informações */
export interface SysDictData extends BaseEntity {
  /** dicionário Código */
  dictCode?: number;
  /** Rótulo */
  dictLabel?: string;
  /** Valor */
  dictValue?: string;
  /** Tipo de dicionário */
  dictType?: string;
  /** Classe CSS */
  cssClass?: string;
  /** tabela dicionário estilo */
  listClass?: string;
  /** Ordem */
  dictSort?: number;
  /** define se Padrão （Y Sim N não) */
  isDefault?: 'Y' | 'N';
  /** status (0 Normal 1 inativo) */
  status?: '0' | '1';
}
