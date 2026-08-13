import type { PageDomain, BaseEntity } from "../common";

/** Ações Log paginação Consultar parâmetros */
export interface OperlogQueryParams extends PageDomain {
  /** Endereço da operação */
  operIp?: string;
  /** Módulo */
  title?: string;
  /** Operador */
  operName?: string;
  /** Tipo */
  businessType?: number;
  /** Status */
  status?: string;
  /** Hora do login */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** Ações Log */
export interface SysOperLog extends BaseEntity {
  /** Ações Nº do log */
  operId?: number;
  /** Módulo */
  title?: string;
  /** Tipo de operação （0=seu ele,1=Novo,2=Editar,3=Excluir,4=autorização,5=Exportar,6=Importar,7=Desconectar,8=Gerar código,9=Limpar dados ） */
  businessType?: number;
  /** requisição método */
  method?: string;
  /** Método HTTP */
  requestMethod?: string;
  /** Ações tipo outro */
  operatorType?: string;
  /** Operador */
  operName?: string;
  /** Nome do departamento */
  deptName?: string;
  /** Endereço da requisição */
  operUrl?: string;
  /** Endereço da operação */
  operIp?: string;
  /** Ações local Ponto */
  operLocation?: string;
  /** Parâmetros da requisição */
  operParam?: string;
  /** Resposta */
  jsonResult?: string;
  /** Erro Mensagem */
  errorMsg?: string;
  /** Data da operação */
  operTime?: Date;
  /** Duração */
  costTime?: number;
  /** status (0 Normal 1 Falha ） */
  status?: '0' | '1';
}
