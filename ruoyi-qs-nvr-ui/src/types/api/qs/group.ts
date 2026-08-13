/**
 * Grupo Entidade
 */
export interface QsGroup {
    /**
     * ID auto incremento do banco
     * correspondente Java: int
     */
    id: number;

    /**
     * código GB28181 da região
     * correspondente Java: String
     */
    deviceId: string;

    /**
     * Nome da área
     * correspondente Java: String
     */
    name: string;

    /**
     * pai min grupo ID
     * correspondente Java: Integer
     */
    parentId: number | null;

    /**
     * ID GB28181 da região pai
     * correspondente Java: String
     */
    parentDeviceId: string | null;

    /**
     * pertence a Grupo GB28181 Código
     * correspondente Java: String
     */
    businessGroup: string;

    /**
     * Região
     * correspondente Java: String
     */
    civilCode: string;

    /**
     * outro nome
     * correspondente Java: String
     */
    alias: string;
}