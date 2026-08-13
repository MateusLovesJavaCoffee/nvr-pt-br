/**
 * Área Entidade
 */
export interface QsRegion {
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
     * ID GB28181 da região pai
     * correspondente Java: Integer
     */
    parentId: number | null;

    /**
     * ID GB28181 da região pai
     * correspondente Java: String
     */
    parentDeviceId: string | null;
}