package com.ruoyi.haikang.isup.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.common.core.domain.RtpServerParam;
import com.ruoyi.haikang.isup.api.RemoteHaiKangIsupService;
import com.ruoyi.haikang.isup.api.domain.HaiKangIsupDeviceInfo;
import com.ruoyi.haikang.isup.api.domain.HaiKangIsupPresetInfo;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.openfeign.FallbackFactory;

/**
 * 海康isup服务降级处理
 *
 * @FileName RemoteHaiKangIsupFallbackFactory
 * @Description
 * @Author fengcheng
 * @date 2026-03-30
 **/
public class RemoteHaiKangIsupFallbackFactory implements FallbackFactory<RemoteHaiKangIsupService> {

    private static final Logger log = LoggerFactory.getLogger(RemoteHaiKangIsupFallbackFactory.class);

    @Override
    public RemoteHaiKangIsupService create(Throwable throwable) {
        log.error("海康isup服务调用失败:{}", throwable.getMessage());

        return new RemoteHaiKangIsupService() {

            @Override
            public R<Integer> getUserId(String ip, String source) {
                return R.fail("Hikvision isup Obter login no dispositivo ID Falha:" + throwable.getMessage());
            }

            @Override
            public R<HaiKangIsupDeviceInfo> getDevInfo(String ip, String source) {
                return R.fail("Hikvision isup Falha ao obter as informações do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlay(RtpServerParam rtpServerParam, String inner) {
                return R.fail("Hikvision isup Iniciar reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlay(Long id, String inner) {
                return R.fail("Hikvision isup Falha ao parar a reprodução:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPtz(Long deviceId, Integer channelId, int PTZCmd, int speed, String inner) {
                return R.fail("Hikvision isup inicia o controle PTZ Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> endPtz(Long deviceId, Integer channelId, int PTZCmd, int speed, String inner) {
                return R.fail("Hikvision isup fim Falha no controle PTZ:" + throwable.getMessage());
            }

            @Override
            public R<Void> setPreset(Long deviceId, Integer channelId, int presetIndex, String inner) {
                return R.fail("Hikvision isup Falha ao salvar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> clearPreset(Long deviceId, Integer channelId, int presetIndex, String inner) {
                return R.fail("Hikvision isup Limpar Preset Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> gotoPreset(Long deviceId, Integer channelId, int presetIndex, String inner) {
                return R.fail("Hikvision isup Falha ao chamar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> cameraAuxControl(Long deviceId, Integer channelId, String operation, boolean isStart, String inner) {
                return R.fail("Hikvision isup auxiliar auxiliar Dispositivo Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Void> cruiseControl(Long deviceId, Integer channelId, String operation, Integer param, String inner) {
                return R.fail("Hikvision isup Falha no controle do tour:" + throwable.getMessage());
            }

            @Override
            public R<List<HaiKangIsupPresetInfo>> getPresetList(Long deviceId, Integer channelId, String inner) {
                return R.fail("Hikvision isup Falha ao obter a lista de presets:" + throwable.getMessage());
            }

            @Override
            public R<ArrayList<HashMap<String, Object>>> getRecMonth(Long deviceId, Integer channelId, String startTime, String endTime, String inner) {
                return R.fail("Hikvision isup Buscar Gravação Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlayback(RtpServerParam rtpServerParam, String inner) {
                return R.fail("Hikvision isup abre início Reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlayback(Long id, String inner) {
                return R.fail("Hikvision isup Parar Reprodução Falha:" + throwable.getMessage());
            }
        };
    }
}
