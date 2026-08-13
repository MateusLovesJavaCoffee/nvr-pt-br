import type { PageDomain, BaseEntity } from "../common";

/** Gravação em nuvem configuração paginação Consultar parâmetros */
export interface CloudRecordQueryParams extends PageDomain {
    /** Nome do aplicativo */
    app?: string;
    /** ID do stream */
    stream?: string;
    /** ID íntegro */
    callId?: string;
    /** Início */
    startTime?: number;
    /** Fim */
    endTime?: number;
    /** ZLM Id */
    mediaServerId?: string;
    /** ID do serviço */
    serverId?: string;
    /** Nome do arquivo */
    fileName?: string;
    /** Arquivo pasta */
    folder?: string;
    /** Caminho do arquivo */
    filePath?: string;
    /** favoritos: arquivos favoritados não são removidos */
    collect?: number;
    /** Tamanho do arquivo */
    fileSize?: number;
    /** Arquivo Duração */
    timeLen?: number;
    /** Buscar Início */
    queryStartTime?: number;
    /** Buscar Fim */
    queryEndTime?: number;
}

/** Gravação em nuvem configuração Informações */
export interface ZlmCloudRecord extends BaseEntity {
    /** chave primária */
    id?: number;
    /** Nome do aplicativo */
    app?: string;
    /** ID do stream */
    stream?: string;
    /** ID íntegro */
    callId?: string;
    /** Início */
    startTime?: number;
    /** Fim */
    endTime?: number;
    /** ZLM Id */
    mediaServerId?: string;
    /** ID do serviço */
    serverId?: string;
    /** Nome do arquivo */
    fileName?: string;
    /** Arquivo pasta */
    folder?: string;
    /** Caminho do arquivo */
    filePath?: string;
    /** favoritos: arquivos favoritados não são removidos */
    collect?: number;
    /** Tamanho do arquivo */
    fileSize?: number;
    /** Arquivo Duração */
    timeLen?: number;
    /** Criado em */
    createTime?: string;
    /** Atualizado em */
    updateTime?: string;
}
