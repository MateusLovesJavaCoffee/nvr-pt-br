
package com.ruoyi.qs.service.impl;

import com.ruoyi.common.core.utils.DateUtils;
import com.ruoyi.common.security.utils.SecurityUtils;
import com.ruoyi.qs.api.domain.QsDeviceAlarm;
import com.ruoyi.qs.mapper.QsDeviceAlarmMapper;
import com.ruoyi.qs.service.IQsDeviceAlarmService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 设备告警Service业务层处理
 *
 * @author ruoyi
 * @date 2026-05-18
 */
@Service
public class QsDeviceAlarmServiceImpl implements IQsDeviceAlarmService {
    @Autowired
    private QsDeviceAlarmMapper qsDeviceAlarmMapper;

    /**
     * 查询设备告警
     *
     * @param id 设备告警主键
     * @return 设备告警
     */
    @Override
    public QsDeviceAlarm selectQsDeviceAlarmById(Long id) {
        return qsDeviceAlarmMapper.selectQsDeviceAlarmById(id);
    }

    /**
     * 查询设备告警列表
     *
     * @param qsDeviceAlarm 设备告警
     * @return 设备告警
     */
    @Override
    public List<QsDeviceAlarm> selectQsDeviceAlarmList(QsDeviceAlarm qsDeviceAlarm) {
        return qsDeviceAlarmMapper.selectQsDeviceAlarmList(qsDeviceAlarm);
    }

    /**
     * 新增设备告警
     *
     * @param qsDeviceAlarm 设备告警
     * @return 结果
     */
    @Override
    public int insertQsDeviceAlarm(QsDeviceAlarm qsDeviceAlarm) {
        // Condicao persistente no dispositivo (perda de sinal num canal sem camera, por
        // exemplo) faz o SDK repetir o mesmo alarme a cada segundo. Medido em campo:
        // ~58 alarmes/min, ~83 mil por dia de um unico gravador -- o suficiente para
        // inundar a tabela e tornar a tela de alarmes inutil. Repeticao do mesmo
        // (dispositivo, canal, tipo) dentro da janela e descartada; a primeira ocorrencia
        // sempre passa. Ver BUGS-ENCONTRADOS B-030.
        if (isRepeticaoRecente(qsDeviceAlarm)) {
            return 0;
        }
        qsDeviceAlarm.setCreateTime(DateUtils.getNowDate());
        try {
            qsDeviceAlarm.setCreateBy(SecurityUtils.getUsername());
        } catch (Exception e) {
            // 内部调用时可能没有用户信息，设置默认值
            qsDeviceAlarm.setCreateBy("system");
        }
        return qsDeviceAlarmMapper.insertQsDeviceAlarm(qsDeviceAlarm);
    }

    /** Janela de supressao de alarme repetido, em segundos. 0 desliga a supressao. */
    @Value("${qs.alarm.janela-supressao-segundos:60}")
    private long janelaSupressaoSegundos;

    /** Ultima insercao aceita por (dispositivo, canal, tipo). */
    private final Map<String, Long> ultimoAlarme = new ConcurrentHashMap<>();

    private boolean isRepeticaoRecente(QsDeviceAlarm alarme) {
        if (janelaSupressaoSegundos <= 0) {
            return false;
        }
        String chave = alarme.getDeviceId() + "|" + alarme.getChannel() + "|" + alarme.getAlarmType();
        long agora = System.currentTimeMillis();
        long janelaMs = janelaSupressaoSegundos * 1000L;

        Long anterior = ultimoAlarme.get(chave);
        if (anterior != null && agora - anterior < janelaMs) {
            return true;
        }
        ultimoAlarme.put(chave, agora);

        // O mapa cresce com a quantidade de (dispositivo, canal, tipo) distintos, que e
        // limitada, mas ainda assim vale expirar o que ja passou da janela.
        if (ultimoAlarme.size() > 512) {
            ultimoAlarme.entrySet().removeIf(e -> agora - e.getValue() >= janelaMs);
        }
        return false;
    }

    /**
     * 修改设备告警
     *
     * @param qsDeviceAlarm 设备告警
     * @return 结果
     */
    @Override
    public int updateQsDeviceAlarm(QsDeviceAlarm qsDeviceAlarm) {
        qsDeviceAlarm.setUpdateTime(DateUtils.getNowDate());
        qsDeviceAlarm.setUpdateBy(SecurityUtils.getUsername());
        return qsDeviceAlarmMapper.updateQsDeviceAlarm(qsDeviceAlarm);
    }

    /**
     * 批量删除设备告警
     *
     * @param ids 需要删除的设备告警主键
     * @return 结果
     */
    @Override
    public int deleteQsDeviceAlarmByIds(Long[] ids) {
        return qsDeviceAlarmMapper.deleteQsDeviceAlarmByIds(ids);
    }

    /**
     * 删除设备告警信息
     *
     * @param id 设备告警主键
     * @return 结果
     */
    @Override
    public int deleteQsDeviceAlarmById(Long id) {
        return qsDeviceAlarmMapper.deleteQsDeviceAlarmById(id);
    }

    /**
     * 批量处理设备告警
     *
     * @param ids 需要处理的设备告警主键集合
     * @param handler 处理人
     * @return 结果
     */
    @Override
    public int batchHandleQsDeviceAlarm(Long[] ids, String handler) {
        return qsDeviceAlarmMapper.batchHandleQsDeviceAlarm(ids, handler, DateUtils.getNowDate());
    }
}
