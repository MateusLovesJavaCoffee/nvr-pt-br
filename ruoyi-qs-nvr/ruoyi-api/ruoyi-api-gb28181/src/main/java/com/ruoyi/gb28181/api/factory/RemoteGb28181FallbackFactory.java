package com.ruoyi.gb28181.api.factory;

import com.ruoyi.common.core.domain.R;
import com.ruoyi.common.core.domain.RtpServerParam;
import com.ruoyi.gb28181.api.RemoteGb28181Service;
import com.ruoyi.gb28181.api.domain.CatalogRequest;
import com.ruoyi.gb28181.api.domain.Device;
import com.ruoyi.gb28181.api.domain.DeviceChannel;
import com.ruoyi.gb28181.api.domain.DeviceConfig;
import com.alibaba.fastjson2.JSONObject;
import com.ruoyi.gb28181.api.domain.Gb28181Platform;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.openfeign.FallbackFactory;
import org.springframework.stereotype.Component;

import java.util.List;

/**
 * gb28181服务降级处理
 *
 * @FileName RemoteGb28181FallbackFactory
 * @Description
 * @Author fengcheng
 * @date 2026-03-30
 **/
@Component
public class RemoteGb28181FallbackFactory implements FallbackFactory<RemoteGb28181Service> {

    private static final Logger log = LoggerFactory.getLogger(RemoteGb28181FallbackFactory.class);

    @Override
    public RemoteGb28181Service create(Throwable throwable) {
        log.error("gb28181服务调用失败:{}", throwable.getMessage());
        return new RemoteGb28181Service() {
            @Override
            public R<Device> getDeviceByDeviceId(String gbDeviceId, String inner) {
                return R.fail("gb28181 pelo dispositivo id Falha ao obter o dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Void> playStreamCmd(RtpServerParam rtpServer, String inner) {
                return R.fail("gb28181 requisição Ao vivo Vídeo Stream Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> playbackStreamCmd(RtpServerParam rtpServer, String inner) {
                return R.fail("gb28181 requisição Reprodução Vídeo Stream Falha:" + throwable.getMessage());
            }

            @Override
            public R<DeviceChannel> getDeviceChannelByChannelId(String gbDeviceId, String gbChannelId, String inner) {
                return R.fail("gb28181 pelo dispositivo id e Canal Obter Dispositivo Canal:" + throwable.getMessage());
            }

            @Override
            public R<Void> streamByeCmd(RtpServerParam rtpServer, String inner) {
                return R.fail("gb28181 requisição Parar Ao vivo Vídeo Stream Falha:" + throwable.getMessage());
            }

            @Override
            public R<List<Device>> getAllDevices(String inner) {
                return R.fail("gb28181 Obter Todos Dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> frontEndCommand(String deviceId, String channelId, Integer cmdCode, Integer parameter1, Integer parameter2, Integer combindCode2, String inner) {
                return R.fail("gb28181 genérico Dispositivo controle comando Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> ptz(String deviceId, String channelId, String command, Integer horizonSpeed, Integer verticalSpeed, Integer zoomSpeed, String inner) {
                return R.fail("gb28181 Falha no controle PTZ:" + throwable.getMessage());
            }

            @Override
            public R<Void> iris(String deviceId, String channelId, String command, Integer speed, String inner) {
                return R.fail("gb28181 Íris Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Void> focus(String deviceId, String channelId, String command, Integer speed, String inner) {
                return R.fail("gb28181 Foco Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryPreset(String deviceId, String channelId, String inner) {
                return R.fail("gb28181 Buscar prévio define posição Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> addPreset(String deviceId, String channelId, Integer presetId, String inner) {
                return R.fail("gb28181 Configurações prévio define posição Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> callPreset(String deviceId, String channelId, Integer presetId, String inner) {
                return R.fail("gb28181 Chamar prévio define posição Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> deletePreset(String deviceId, String channelId, Integer presetId, String inner) {
                return R.fail("gb28181 Excluir prévio define posição Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> addCruisePoint(String deviceId, String channelId, Integer cruiseId, Integer presetId, String inner) {
                return R.fail("gb28181 Falha ao adicionar o ponto ao tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> deleteCruisePoint(String deviceId, String channelId, Integer cruiseId, Integer presetId, String inner) {
                return R.fail("gb28181 Falha ao excluir o ponto do tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> setCruiseSpeed(String deviceId, String channelId, Integer cruiseId, Integer speed, String inner) {
                return R.fail("gb28181 Falha ao definir a velocidade do tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> setCruiseTime(String deviceId, String channelId, Integer cruiseId, Integer time, String inner) {
                return R.fail("gb28181 Falha ao definir o tempo de permanência do tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> startCruise(String deviceId, String channelId, Integer cruiseId, String inner) {
                return R.fail("gb28181 Falha ao iniciar o tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopCruise(String deviceId, String channelId, Integer cruiseId, String inner) {
                return R.fail("gb28181 Falha ao parar o tour:" + throwable.getMessage());
            }

            @Override
            public R<Void> startScan(String deviceId, String channelId, Integer scanId, String inner) {
                return R.fail("gb28181 abre início automático varre descreve Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopScan(String deviceId, String channelId, Integer scanId, String inner) {
                return R.fail("gb28181 Parar automático varre descreve Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> setScanLeft(String deviceId, String channelId, Integer scanId, String inner) {
                return R.fail("gb28181 Configurações automático varre descreve esquerda borda limite Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> setScanRight(String deviceId, String channelId, Integer scanId, String inner) {
                return R.fail("gb28181 Configurações automático varre descreve direita borda limite Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> setScanSpeed(String deviceId, String channelId, Integer scanId, Integer speed, String inner) {
                return R.fail("gb28181 Configurações automático varre descreve Velocidade Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> wiper(String deviceId, String channelId, String command, String inner) {
                return R.fail("gb28181 Falha no controle do limpador:" + throwable.getMessage());
            }

            @Override
            public R<Void> auxiliarySwitch(String deviceId, String channelId, String command, Integer switchId, String inner) {
                return R.fail("gb28181 auxiliar auxiliar Interruptor Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Void> registerPlatform(Gb28181Platform platform, String inner) {
                return R.fail("gb28181 Plataforma nível vincula registra Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> unregisterPlatform(Gb28181Platform platform, String inner) {
                return R.fail("gb28181 Plataforma nível vincula Cancelar registro Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> sendHeartbeat(Gb28181Platform platform, String inner) {
                return R.fail("gb28181 Plataforma nível vincula envia centro salta Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> sendDeviceInfo(Gb28181Platform platform, String inner) {
                return R.fail("gb28181 Plataforma nível vincula envia informações do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Void> sendCatalog(CatalogRequest catalogRequest, String inner) {
                return R.fail("gb28181 Plataforma nível vincula envia Pasta Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> startPlatformCascade(Long platformId, String inner) {
                return R.fail("gb28181 Falha ao iniciar o cascateamento da plataforma:" + throwable.getMessage());
            }

            @Override
            public R<Void> stopPlatformCascade(Long platformId, String inner) {
                return R.fail("gb28181 Plataforma nível vincula Parar Falha:" + throwable.getMessage());
            }

            @Override
            public R<Void> restartPlatformCascade(Long platformId, String inner) {
                return R.fail("gb28181 Plataforma nível vincula Falha ao reiniciar:" + throwable.getMessage());
            }

            @Override
            public R<Void> pushCatalog(Long platformId, String inner) {
                return R.fail("gb28181 Falha ao enviar o catálogo pelo cascateamento:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryDeviceConfig(String gbDeviceId, String configType, String inner) {
                return R.fail("gb28181 Falha ao consultar a configuração do dispositivo:" + throwable.getMessage());
            }

            @Override
            public R<Object> updateDeviceConfig(String gbDeviceId, DeviceConfig deviceConfig, String inner) {
                return R.fail("gb28181 Editar Configuração do dispositivo Falha:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryHomePosition(String gbDeviceId, String channelId, String inner) {
                return R.fail("gb28181 Falha ao consultar a posição de vigília:" + throwable.getMessage());
            }

            @Override
            public R<Object> updateHomePosition(String gbDeviceId, String channelId, DeviceConfig deviceConfig, String inner) {
                return R.fail("gb28181 Falha ao definir a posição de vigília:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryCruiseTrackList(String gbDeviceId, String channelId, String inner) {
                return R.fail("gb28181 Falha ao consultar a lista de tours:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryCruiseTrack(String gbDeviceId, String channelId, Integer number, String inner) {
                return R.fail("gb28181 Buscar Tour Falha:" + throwable.getMessage());
            }

            @Override
            public R<Object> queryPTZPosition(String gbDeviceId, String channelId, String inner) {
                return R.fail("gb28181 PTZ preciso padrão Status Falha na consulta:" + throwable.getMessage());
            }

            @Override
            public R<Object> querySDCardStatus(String gbDeviceId, String channelId, String inner) {
                return R.fail("gb28181 Status do cartão SD Falha na consulta:" + throwable.getMessage());
            }

            @Override
            public R<Object> alarmResetControl(String gbDeviceId, String channelId, String alarmMethod, String alarmType, String inner) {
                return R.fail("gb28181 Alarme copia posição Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> iFrameControl(String gbDeviceId, String channelId, String inner) {
                return R.fail("gb28181 força controla fecha chave quadro Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> homePositionControl(String gbDeviceId, String channelId, DeviceConfig deviceConfig, String inner) {
                return R.fail("gb28181 Posição de vigília Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> ptzPreciseControl(String gbDeviceId, String channelId, JSONObject ptzPreciseCtrl, String inner) {
                return R.fail("gb28181 PTZ Falha no controle preciso:" + throwable.getMessage());
            }

            @Override
            public R<Object> deviceUpgradeControl(String gbDeviceId, String channelId, String firmware, String fileURL, String manufacturer, String sessionID, String inner) {
                return R.fail("gb28181 Dispositivo software item atualização Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> formatSDCardControl(String gbDeviceId, String channelId, Integer sdCardId, String inner) {
                return R.fail("gb28181 Armazenamento Cartão Formatar Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> targetTrackControl(String gbDeviceId, String channelId, String targetTrack, String deviceId2, JSONObject targetArea, String inner) {
                return R.fail("gb28181 item rótulo segue rastreia Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Long> captureAndSave(String gbDeviceId, String channelId, String snapshotType, String inner) {
                return R.fail("gb28181 Snapshot Falha no controle:" + throwable.getMessage());
            }

            @Override
            public R<Object> timeCheckCmd(String gbDeviceId, String inner) {
                return R.fail("gb28181 Sincronizar hora do dispositivo Falha no controle:" + throwable.getMessage());
            }

            
        };
    }
}
