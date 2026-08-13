package com.ruoyi.qs.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.qs.api.RemoteQsDeviceService;
import com.ruoyi.qs.api.domain.QsDevice;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.openfeign.FallbackFactory;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;

/**
 * 视频监控设备服务降级处理
 *
 * @FileName RemoteQsDeviceFallbackFactory
 * @Description
 * @Author fengcheng
 * @date 2026-03-28
 **/
@Component
public class RemoteQsDeviceFallbackFactory implements FallbackFactory<RemoteQsDeviceService> {

    private static final Logger log = LoggerFactory.getLogger(RemoteQsDeviceFallbackFactory.class);

    @Override
    public RemoteQsDeviceService create(Throwable throwable) {
        log.error("视频监控设备服务调用失败:{}", throwable.getMessage());

        return new RemoteQsDeviceService() {
            @Override
            public R<List<QsDevice>> list(QsDevice qsDevice, String source) {
                return R.fail("Falha ao consultar o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> updateQsDeviceStatusList(Set<Long> onlineDeviceSet, String deviceStatus, String inner) {
                return R.fail("Falha ao atualizar o status do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> updateQsDevice(QsDevice qsDevice, String inner) {
                return R.fail("Falha ao editar o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<QsDevice> getQsDeviceStream(String stream, String inner) {
                return R.fail("pelo stream id Falha ao obter o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<QsDevice> getQsDeviceInfo(Long id, String inner) {
                return R.fail("Falha ao obter os detalhes do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<QsDevice> task(String inner) {
                return R.fail("Falha na tarefa de status dos dispositivos:" + throwable.getMessage());
            }

            @Override
            public R<Void> cleanRecordPlanId(Long planId, String inner) {
                return R.fail("limpeza de dispositivos da programação id Falha:" + throwable.getMessage());
            }

            @Override
            public R<List<QsDevice>> queryByIds(List<Long> startDeviceIdList, String inner) {
                return R.fail("pelo dispositivo id Falha na consulta em lote das informações dos dispositivos:" + throwable.getMessage());
            }

            @Override
            public R<Integer> countRecordPlanDevice(Long planId, String inner) {
                return R.fail("pela programação id Falha ao contar os dispositivos:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> addQsDevice(QsDevice qsDevice, String inner) {
                return R.fail("Falha ao cadastrar o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> updateDeviceStatusByGbDeviceId(String gbDeviceId, String deviceStatus, String inner) {
                return R.fail("por  gbDeviceId Falha ao atualizar o status do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> updateDeviceStatusByJtMobileNo(String jtMobileNo, String deviceStatus, String inner) {
                return R.fail("por  jtMobileNo Falha ao atualizar o status do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<QsDevice> getDeviceByGbCode(String gbCode, String inner) {
                return R.fail("por  gbCode Falha ao obter o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<QsDevice> getDeviceByDeviceCode(String deviceCode, String inner) {
                return R.fail("por  deviceCode Falha ao obter o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> updateSubscribeStatus(Long id, Integer subscribeCatalogStatus, Integer subscribeAlarmStatus, String subscribeTime, String inner) {
                return R.fail("Falha ao atualizar o status da assinatura:" + throwable.getMessage());
            }
        };
    }
}
