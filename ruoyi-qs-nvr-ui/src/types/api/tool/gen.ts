import type { PageDomain, BaseEntity } from "../common";

/** dados tabela paginação Consultar parâmetros */
export interface GenQueryParams extends PageDomain {
  /** Nome da tabela */
  tableName?: string;
  /** Descrição da tabela */
  tableComment?: string;
  /** Criado em */
  params?: {
    beginTime?: string;
    endTime?: string;
  };
}

/** código Gerar negócio serviço Informações */
export interface GenTable extends BaseEntity {
  /** chave primária Código */
  tableId?: number;
  /** Nome da tabela */
  tableName?: string;
  /** Descrição da tabela */
  tableComment?: string;
  /** Vincular tabela pai tabela nome */
  subTableName?: string;
  /** este tabela Vincular tabela pai externo chave */
  subTableFkName?: string;
  /** Nome da classe de entidade(primeiro texto letra grande escreve) */
  className?: string;
  /** usa modo painel （crud único tabela Ações tree árvore tabela Ações sub principal filho tabela Ações ） */
  tplCategory?: 'crud' | 'tree' | 'sub'
  /** Tipo de front-end （element-ui Modelo element-plus Modelo ） */
  tplWebType?: 'element-ui' | 'element-plus'
  /** Pacote de destino */
  packageName?: string;
  /** Nome do módulo */
  moduleName?: string;
  /** Nome da funcionalidade */
  businessName?: string;
  /** Descrição da funcionalidade */
  functionName?: string;
  /** Gerar Autor */
  functionAuthor?: string;
  /** Forma de geração （0zip Arquivo .zip 1 Caminho personalizado ） */
  genType?: '0' | '1'
  /** Gerar caminho （ não preenche Padrão item(ns) item caminho ） */
  genPath?: string;
   /** seu ele Gerar Opção */
   options?: string;
  /** Campo de código da árvore  */
  treeCode?: string;
  /** Campo de código do pai */
  treeParentCode?: string;
  /** Campo de nome da árvore */
  treeName?: string;
  /** Menu superior ID campo */
  parentMenuId?: string;
  /** Menu superior Nome campo */
  parentMenuName?: string;
  /** colunas da tabela Informações */
  columns?: GenTableColumn[]
}

/** Gerar colunas da tabela Campos */
export interface GenTableColumn extends BaseEntity {
  /** chave primária Código */
  columnId?: number
  /** pertence propriedade tabela Código */
  tableId?: number
  /** coluna Nome */
  columnName?: string
  /** coluna Descrição */
  columnComment?: string
  /** coluna Tipo */
  columnType?: string
  /** Java Tipo */
  javaType?: string
  /** Java Nome do campo */
  javaField?: string
  /** define se chave primária （1 sim) */
  isPk?: '1' | '0'
  /** define se próprio adiciona （1 sim) */
  isIncrement?: '1' | '0'
  /** define se Obrigatório （1 sim) */
  isRequired?: '1' | '0'
  /** define se é Inserir campo （1 sim) */
  isInsert?: '1' | '0'
  /** define se Editar campo （1 sim) */
  isEdit?: '1' | '0'
  /** define se Lista campo （1 sim) */
  isList?: '1' | '0'
  /** define se Buscar campo （1 sim) */
  isQuery?: '1' | '0'
  /** Tipo de busca （EQ igual a,NE diferente de,GT grande em 、LT pequeno em 、LIKE modo desfoque 、BETWEEN faixa ） */
  queryType?: 'EQ' | 'NE' | 'GT' | 'LT' | 'LIKE' | 'BETWEEN'
  /** Componente （input Campo de texto 、textarea Área de texto 、select Lista suspensa 、caixa de seleção、radio Botão de opção 、datetime Seletor de data 、image Upload de imagem controle 、upload Upload de arquivo controle 、editor Editor de texto rico ） */
  htmlType?: string
  /** Tipo de dicionário */
  dictType?: string
  /** Ordem */
  sort?: number
}

/** código Configuração da geração resposta */
export interface GenTableInfoResult {
  /** tabela Informações */
  info: GenTable
  /** coluna Informações Lista */
  rows: GenTableColumn[]
  /** todos tabela Informações */
  tables: GenTable[]
}
