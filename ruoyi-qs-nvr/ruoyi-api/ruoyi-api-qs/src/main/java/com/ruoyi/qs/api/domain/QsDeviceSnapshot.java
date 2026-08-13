package com.ruoyi.qs.api.domain;

import com.ruoyi.common.core.annotation.Excel;
import com.ruoyi.common.core.annotation.Excel.ColumnType;
import com.ruoyi.common.core.web.domain.BaseEntity;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.Date;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class QsDeviceSnapshot extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @Excel(name = "Código", cellType = ColumnType.NUMERIC)
    private Long id;

    private Long deviceId;

    @Excel(name = "Código do dispositivo")
    private String deviceCode;

    @Excel(name = "Nome do dispositivo")
    private String deviceName;

    @Excel(name = "Endereço do arquivo")
    private String fileUrl;

    private String filePath;

    @Excel(name = "Tamanho do arquivo", cellType = ColumnType.NUMERIC)
    private Long fileSize;

    @Excel(name = "Nome do arquivo")
    private String fileName;

    @Excel(name = "Tipo de arquivo")
    private String fileType;

    @Excel(name = "Tipo de snapshot", readConverterExp = "manual=Manual,alarm=Alarme,schedule=Programado,preview=Ao vivo")
    private String snapshotType;

    @Excel(name = "Tipo de SDK", readConverterExp = "hik=Hikvision,hik_isup=Hikvision ISUP,dahua=Dahua,uniview=Uniview,tiandy=Tiandy,gb28181=GB28181")
    private String sdkType;

    @Excel(name = "Nº do canal", cellType = ColumnType.NUMERIC)
    private Long channel;

    @Excel(name = "Hora do snapshot", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date captureTime;

    @Excel(name = "Largura", cellType = ColumnType.NUMERIC)
    private Integer width;

    @Excel(name = "Altura", cellType = ColumnType.NUMERIC)
    private Integer height;

    @Excel(name = "Latitude")
    private BigDecimal latitude;

    @Excel(name = "Longitude")
    private BigDecimal longitude;
}
