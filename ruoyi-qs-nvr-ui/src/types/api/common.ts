/** API genérico resposta Tipo */
export interface AjaxResult<T = any> {
  /** Status código */
  code: number
  /** conteúdo retornado */
  msg: string
  /** dados objeto */
  data?: T
}

/** API tabela resposta Tipo */
export interface TableDataInfo<T = any> {
  /** Status código */
  code: number
  /** conteúdo retornado */
  msg: string
  /** total registra número */
  total: number
  /** Lista dados */
  rows: T[]
}

/** paginação Parâmetro Tipo */
export interface PageDomain {
  /** Atual registra Início Índice */
  pageNum?: number
  /** a cada página Exibir registra número */
  pageSize?: number
  /** Ordem coluna */
  orderByColumn?: string
  /** Ordem Direção desc ou asc */
  isAsc?: string
  /** paginação Parâmetro combina trata converte */
  reasonable?: boolean
}

/** Entity base tipo */
export interface BaseEntity {
  /** Buscar valor */
  searchValue?: string
  /** Criado por */
  createBy?: string
  /** Criado em */
  createTime?: string
  /** quem atualizou */
  updateBy?: string
  /** Atualizado em */
  updateTime?: string
  /** Observação */
  remark?: string
  /** Parâmetros da requisição */
  params?: Record<string, any>
}

/** Treeselect estrutura de árvore Tipo */
export interface TreeSelect {
  /** ID do nó */
  id?: number
  /** Nome do nó */
  label?: string
  /** Nó Inativo */
  disabled: boolean
  /** filho Nó */
  children: TreeSelect[]
}

/** Colunas Informações */
export interface TableShowColumns {
  // Exibir Nome
  label: string
  // define se exibe
  visible: boolean
}

/** Upload de arquivo resposta dados */
export interface UploadFileResult extends AjaxResult {
  /** Nome do arquivo （ pacote contém caminho ） */
  fileName: string
  /** Nome do arquivo （ não contém caminho ） */
  newFileName: string
  /** concluído inteiro URL Endereço */
  url: string
  /** original Nome do arquivo */
  originalFilename: string
}
