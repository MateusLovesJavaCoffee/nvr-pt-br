package com.ruoyi.dahua.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.common.core.domain.RtpServerParam;
import com.ruoyi.dahua.api.RemoteDaHuaService;
import com.ruoyi.dahua.api.domain.DahuaDevice;
import com.ruoyi.dahua.api.domain.LoginDevice;
import com.ruoyi.dahua.api.domain.DahuaRecordDownloadRequest;
import com.ruoyi.dahua.api.domain.DahuaRecordDownloadResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.openfeign.FallbackFactory;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.HashMap;

/**
 * 大华sdk服务降级处理
 *
 * @FileName RemoteDaHuaFallbackFactory
 * @Description
 * @Author fengcheng
 * @date 2026-03-30
 **/
@Component
public class RemoteDaHuaFallbackFactory implements FallbackFactory<RemoteDaHuaService> {

    private static final Logger log = LoggerFactory.getLogger(RemoteDaHuaFallbackFactory.class);


    @Override
    public RemoteDaHuaService create(Throwable throwable) {
        log.error("大华sdk服务调用失败:{}", throwable.getMessage());
        return new RemoteDaHuaService() {
            @Override
            public R<Void> loginDevice(LoginDevice loginDevice, String source) {
                return R.fail("Dahua SDK login Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> isUserId(String ip, String source) {
                return R.fail("Dahua SDK Buscar define se login Falha:" + throwable.getMessage());
            }

            @Override
            public R<String> getTime(String ip, String source) {
                return R.fail("Dahua SDK Dispositivo Obter hora Falha:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> setTime(Long id, String date, boolean type, String source) {
                return R.fail("Dahua SDK Dispositivo Configurações Horário Falha:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> reboot(Long id, String source) {
                return R.fail("Dahua SDK Dispositivo Falha ao reiniciar:" + throwable.getMessage());
            }

            @Override
            public R<DahuaDevice> getDahuaDevice(String ip, String source) {
                return R.fail("Dahua SDK Obter ativo Conectar Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> logoutDevice(String ip, String source) {
                return R.fail("Dahua SDK sai sai Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlay(RtpServerParam rtpServerParam, String source) {
                return R.fail("Dahua SDK Iniciar reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlay(Long id, String source) {
                return R.fail("Dahua SDK Falha ao parar a reprodução:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> ptzControlUpStart(Long id, int channelId, String direction, Integer speed, String source) {
                return R.fail("Dahua SDK Controle PTZ abre início Falha:" + throwable.getMessage());
            }

            @Override
            public R<Boolean> ptzControlUpEnd(Long id, int channelId, String direction, String source) {
                return R.fail("Dahua SDK Controle PTZ Parar Falha:" + throwable.getMessage());
            }

            @Override
            public R<ArrayList<HashMap<String, Object>>> getPresetList(Long id, int channelId, String source) {
                return R.fail("Dahua SDK Falha ao obter a lista de presets:" + throwable.getMessage());
            }

            @Override
            public R<Void> setPreset(Long id, int channelId, int presetIndex, String source) {
                return R.fail("Dahua SDK Falha ao salvar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> delPreset(Long id, int channelId, int presetIndex, String source) {
                return R.fail("Dahua SDK Falha ao excluir o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> invokePreset(Long id, int channelId, int presetIndex, String source) {
                return R.fail("Dahua SDK Falha ao chamar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> controlLight(Long id, int channelId, int action, String source) {
                return R.fail("Dahua SDK Falha no controle de iluminação:" + throwable.getMessage());
            }

            @Override
            public R<Void> controlWiper(Long id, int channelId, int action, String source) {
                return R.fail("Dahua SDK Falha no controle do limpador:" + throwable.getMessage());
            }

            @Override
            public R<Void> startTour(Long id, int channelId, int tourIndex, String source) {
                return R.fail("Dahua SDK Falha ao iniciar o tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopTour(Long id, int channelId, String source) {
                return R.fail("Dahua SDK Falha ao parar o tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> addPresetToTour(Long id, int channelId, int tourIndex, int presetIndex, String source) {
                return R.fail("Dahua SDK Falha ao adicionar o preset ao tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> removePresetFromTour(Long id, int channelId, int tourIndex, int presetIndex, String source) {
                return R.fail("Dahua SDK Falha ao remover o preset do tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> clearTour(Long id, int channelId, int tourIndex, String source) {
                return R.fail("Dahua SDK Falha ao limpar o tour:" + throwable.getMessage());
            }

            @Override
            public R<ArrayList<HashMap<String, Object>>> queryRecord(Long id, int channelId, String startTime, String endTime, String source) {
                return R.fail("Dahua SDK Buscar Gravação Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlayback(RtpServerParam rtpServerParam, String source) {
                return R.fail("Dahua SDK Iniciar gravação Reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlayback(Long id, String source) {
                return R.fail("Dahua SDK Parar gravação Reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Long> captureAndSave(Long id, int channelId, String snapshotType, String source) {
                return R.fail("Dahua SDK Snapshot e Falha ao salvar:" + throwable.getMessage());
            }

            @Override
            public R<DahuaRecordDownloadResponse> downloadRecord(DahuaRecordDownloadRequest request, String source) {
                return R.fail("Dahua SDK Falha ao baixar a gravação:" + throwable.getMessage());
            }
        };
    }
}
