package com.ruoyi.haikang.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.common.core.domain.RtpServerParam;
import com.ruoyi.haikang.api.RemoteHaiKangService;
import com.ruoyi.haikang.api.domain.HaikangDeviceInfo;
import com.ruoyi.haikang.api.domain.LoginDevice;
import com.ruoyi.haikang.api.domain.PresetInfo;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.openfeign.FallbackFactory;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

/**
 * 海康sdk服务降级处理
 *
 * @FileName RemoteHaiKangFallbackFactory
 * @Description
 * @Author fengcheng
 * @date 2026-03-28
 **/
@Component
public class RemoteHaiKangFallbackFactory implements FallbackFactory<RemoteHaiKangService> {

    private static final Logger log = LoggerFactory.getLogger(RemoteHaiKangFallbackFactory.class);

    @Override
    public RemoteHaiKangService create(Throwable throwable) {
        log.error("海康sdk服务调用失败:{}", throwable.getMessage());
        return new RemoteHaiKangService() {
            @Override
            public R<Integer> loginDevice(LoginDevice loginDevice, String source) {
                return R.fail("Hikvision SDK login Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> logoutDevice(String ip, String source) {
                return R.fail("Hikvision SDK Dispositivo Cancelar registro Falha:" + throwable.getMessage());
            }

            @Override
            public R<Integer> getUserId(String ip, String source) {
                return R.fail("Hikvision SDK Obter login no dispositivo ID Falha:" + throwable.getMessage());
            }

            @Override
            public R<HaikangDeviceInfo> getDeviceInfo(String ipAddress, String source) {
                return R.fail("Hikvision SDK Obter Dispositivo Parâmetros básicos Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlay(RtpServerParam rtpServerParam, String source) {
                return R.fail("Hikvision SDK Iniciar reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlay(Long id, String inner) {
                return R.fail("Hikvision SDK Falha ao parar a reprodução:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlayControl(Long deviceId, int channelId, String direction, String source) {
                return R.fail("Hikvision SDK inicia o controle PTZ Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> endPlayControl(Long deviceId, int channelId, String direction, String source) {
                return R.fail("Hikvision SDK fim Falha no controle PTZ:" + throwable.getMessage());
            }

            @Override
            public R<Void> restartDevice(Long deviceId, String source) {
                return R.fail("Hikvision SDK Falha ao reiniciar o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Void> shutDown(Long deviceId, String source) {
                return R.fail("Hikvision SDK Fechar Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<HashMap<String, Object>> getCurrentAudio(Long deviceId, int channelId, String source) {
                return R.fail("Hikvision SDK Obter Dispositivo Áudio Código Parâmetro Falha:" + throwable.getMessage());
            }

            @Override
            public R<List<PresetInfo>> getPresets(Long deviceId, int channelId, String source) {
                return R.fail("Hikvision SDK Falha ao obter a lista de presets:" + throwable.getMessage());
            }

            @Override
            public R<Void> setPresets(Long deviceId, int channelId, int presetIndex, String source) {
                return R.fail("Hikvision SDK Falha ao salvar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> delPresets(Long deviceId, int channelId, int presetIndex, String source) {
                return R.fail("Hikvision SDK Limpar Preset Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> invokePresets(Long deviceId, int channelId, int presetIndex, String source) {
                return R.fail("Hikvision SDK Falha ao chamar o preset:" + throwable.getMessage());
            }

            @Override
            public R<Void> cameraAuxControl(Long deviceId, int channelId, String operation, boolean isStart, String source) {
                return R.fail("Hikvision SDK auxiliar auxiliar Dispositivo Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Void> cruiseControl(Long deviceId, int channelId, String operation, Integer param, String source) {
                return R.fail("Hikvision SDK Falha no controle do tour:" + throwable.getMessage());
            }

            @Override
            public R<HashMap<String, Object>> getPTZcfg(Long deviceId, int channelId, String source) {
                return R.fail("Hikvision SDK Obter Speed dome PTZ Parâmetro Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> setPTZcfg(Long deviceId, int channelId, short p, short t, short z, String source) {
                return R.fail("Hikvision SDK Configurações Speed dome PTZ Parâmetro Falha:" + throwable.getMessage());
            }

            @Override
            public R<HashMap<String, Object>> getPTZAbsoluteEx(Long deviceId, int channelId, String source) {
                return R.fail("Hikvision SDK Obter Alta Precisão PTZ Falha ao configurar a posição absoluta:" + throwable.getMessage());
            }

            @Override
            public R<String> getDevTime(Long deviceId, String source) {
                return R.fail("Hikvision SDK Obter Hora do dispositivo Parâmetro Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> setDevTime(Long deviceId, String time, String source) {
                return R.fail("Hikvision SDK Configurações Hora do dispositivo Parâmetro Falha:" + throwable.getMessage());
            }

            @Override
            public R<ArrayList<HashMap<String, Object>>> getRecMonth(Long deviceId, int channelId, String startTime, String endTime, String source) {
                return R.fail("Hikvision SDK Buscar Gravação Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlayback(RtpServerParam rtpServerParam, String source) {
                return R.fail("Hikvision SDK abre início Reprodução Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlayback(Long id, String inner) {
                return R.fail("Hikvision SDK Parar Reprodução Falha:" + throwable.getMessage());
            }
        };
    }
}
