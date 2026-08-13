package com.ruoyi.qs.api.domain;

import com.ruoyi.common.core.annotation.Excel;
import com.ruoyi.common.core.annotation.Excel.ColumnType;
import com.ruoyi.common.core.web.domain.BaseEntity;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Date;
import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class QsDeviceAlarm extends BaseEntity {
    private static final long serialVersionUID = 1L;

    @Excel(name = "Código", cellType = ColumnType.NUMERIC)
    private Long id;

    private Long deviceId;

    @Excel(name = "Código do dispositivo")
    private String deviceCode;

    @Excel(name = "Nome do dispositivo")
    private String deviceName;

    @Excel(name = "Tipo de alarme", readConverterExp = "motion=Detecção de movimento,video_loss=Perda de vídeo,cover=Obstrução de vídeo,cross_line=Cruzamento de linha,enter_area=Intrusão em área,leave_area=Saída de área,object_remove=Objeto removido,object_leave=Objeto abandonado,face_detection=Detecção de face,other=Outros")
    private String alarmType;

    @Excel(name = "Prioridade", readConverterExp = "low=Baixa,medium=Média,high=Alta,critical=Urgente")
    private String alarmLevel;

    @Excel(name = "Tipo de SDK", readConverterExp = "hik=Hikvision,hik_isup=Hikvision ISUP,dahua=Dahua,uniview=Uniview,tiandy=Tiandy,gb28181=GB28181")
    private String sdkType;

    @Excel(name = "Nº do canal", cellType = ColumnType.NUMERIC)
    private Integer channel;

    @Excel(name = "Data do alarme", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date alarmTime;

    @Excel(name = "Descrição do alarme")
    private String alarmContent;

    @Excel(name = "Endereço da imagem")
    private String imageUrl;

    @Excel(name = "Tratado", readConverterExp = "0=Pendente,1=Tratado")
    private Integer handled;

    @Excel(name = "Tratado por")
    private String handler;

    @Excel(name = "Data do tratamento", width = 30, dateFormat = "yyyy-MM-dd HH:mm:ss")
    private Date handleTime;

    @Excel(name = "Observação")
    private String remark;

    /**
     * 批量处理用的id数组
     */
    private Long[] ids;
}
