package com.ruoyi.jt1078.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.common.core.domain.RtpServerParam;
import com.ruoyi.jt1078.api.RemoteJt1078Service;
import com.ruoyi.jt1078.api.domain.Jt1078Device;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cloud.openfeign.FallbackFactory;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;

/**
 * jt1078服务降级处理
 *
 * @author fengcheng
 */
@Slf4j
@Component
public class RemoteJt1078FallbackFactory implements FallbackFactory<RemoteJt1078Service> {

    @Override
    public RemoteJt1078Service create(Throwable throwable) {
        log.error("jt1078服务调用失败:{}", throwable.getMessage());
        return new RemoteJt1078Service() {
            @Override
            public R<Jt1078Device> getDeviceByMobileNo(String mobileNo, String inner) {
                return R.fail("Obter jt1078 Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> playStreamCmd(RtpServerParam rtpServer, String inner) {
                return R.fail("jt1078 requisição Ao vivo Vídeo Stream Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> streamByeCmd(RtpServerParam rtpServer, String inner) {
                return R.fail("jt1078 Parar Vídeo Stream Falha:" + throwable.getMessage());
            }

            @Override
            public R<List<Jt1078Device>> getAllDevices(String inner) {
                return R.fail("jt1078 Obter Todos Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzRotate(String mobileNo, int channelNo, int direction, int speed, String inner) {
                return R.fail("jt1078 Falha ao girar o PTZ:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzFocus(String mobileNo, int channelNo, int direction, int speed, String inner) {
                return R.fail("jt1078 Falha ao ajustar o foco do PTZ:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzIris(String mobileNo, int channelNo, int direction, int speed, String inner) {
                return R.fail("jt1078 PTZ chama inteiro Íris Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzWiper(String mobileNo, int channelNo, int control, String inner) {
                return R.fail("jt1078 PTZ Falha no controle do limpador:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzInfrared(String mobileNo, int channelNo, int control, String inner) {
                return R.fail("jt1078 iluminação infravermelha Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptzZoom(String mobileNo, int channelNo, int direction, int speed, String inner) {
                return R.fail("jt1078 PTZ Zoom Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<ArrayList<HashMap<String, Object>>> queryRecord(String mobileNo, int channelNo, String startTime, String endTime, String inner) {
                return R.fail("jt1078 Buscar Gravação Arquivo Lista Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> playback(RtpServerParam rtpServer, String startTime, String endTime, int playbackMode, int playbackSpeed, String inner) {
                return R.fail("jt1078 remoto processo Reprodução de gravações Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> playbackControl(String mobileNo, int channelNo, int playbackMode, int playbackSpeed, String playbackTime, String inner) {
                return R.fail("jt1078 Reprodução de gravações Falha no controle:" + throwable.getMessage());
            }
        };
    }
}
