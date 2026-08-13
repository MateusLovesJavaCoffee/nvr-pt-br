package com.ruoyi.qs.utils;

import com.ruoyi.qs.api.domain.QsDevice;
import com.ruoyi.qs.mapper.QsDeviceMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;

/**
 * Captura a imagem de apresentacao do dispositivo (a foto que aparece na listagem).
 *
 * <p>Usa o endpoint {@code /index/api/getSnap} do ZLMediaKit, que abre a RTSP, extrai um
 * quadro e fecha -- sem manter stream publicado. E o unico caminho que funciona no momento
 * do CADASTRO, quando ainda nao existe stream nenhum: o {@code snapOnPlay} do modulo zlm so
 * dispara quando a midia chega, e o {@code getVideoSnapshot} do controller espera um arquivo
 * de video local, nao uma RTSP ao vivo.
 *
 * <p>Assincrono de proposito. A captura leva alguns segundos (o gravador precisa entregar um
 * quadro-chave) e o cadastro nao pode ficar esperando por isso; se falhar, o dispositivo fica
 * sem foto e nada mais e afetado.
 */
@Slf4j
@Component
public class SnapshotDispositivo {

    @Autowired
    private QsDeviceMapper qsDeviceMapper;

    /** Host do ZLMediaKit visto de dentro da rede (nao e o endereco entregue ao navegador). */
    @Value("${media.ip}")
    private String mediaIp;

    @Value("${media.http-port:8092}")
    private int mediaHttpPort;

    @Value("${media.secret}")
    private String mediaSecret;

    /** Diretorio onde a imagem e gravada; o mesmo que o nginx serve em /statics. */
    @Value("${file.path}")
    private String filePath;

    @Value("${file.domain}")
    private String fileDomain;

    @Value("${file.prefix}")
    private String filePrefix;

    /** Tempo que o ZLM pode gastar tentando obter o quadro. */
    private static final int TIMEOUT_SNAP_SEG = 15;

    /**
     * Captura a imagem e grava a URL em {@code qs_device.snap}.
     *
     * <p>A escrita no banco acontece aqui dentro de proposito: {@code @Async} so vale quando a
     * chamada passa pelo proxy do Spring, ou seja quando vem de OUTRO bean. Se o servico
     * chamasse um metodo assincrono dele mesmo, rodaria sincrono e travaria o cadastro pelo
     * tempo da captura.
     */
    @Async("taskExecutor")
    public void capturarEGravar(QsDevice device) {
        String url = capturar(device);
        if (url == null) {
            return;
        }
        QsDevice atualiza = new QsDevice();
        atualiza.setId(device.getId());
        atualiza.setSnap(url);
        qsDeviceMapper.updateQsDevice(atualiza);
    }

    /**
     * Captura a imagem.
     *
     * @return a URL publica da imagem, ou {@code null} se nao foi possivel capturar
     */
    private String capturar(QsDevice device) {
        if (device == null || device.getLiveAddress() == null || device.getLiveAddress().isEmpty()) {
            return null;
        }
        String nome = "device-" + device.getDeviceCode() + ".jpg";
        Path destino = Paths.get(filePath, "snap", nome);

        try {
            Files.createDirectories(destino.getParent());
            String url = String.format("http://%s:%d/index/api/getSnap?secret=%s&url=%s&timeout_sec=%d&expire_sec=1",
                    mediaIp, mediaHttpPort,
                    URLEncoder.encode(mediaSecret, StandardCharsets.UTF_8),
                    URLEncoder.encode(device.getLiveAddress(), StandardCharsets.UTF_8),
                    TIMEOUT_SNAP_SEG);

            HttpURLConnection con = (HttpURLConnection) new URL(url).openConnection();
            con.setRequestMethod("GET");
            con.setConnectTimeout(5_000);
            // Margem sobre o timeout do ZLM: ele pode gastar TIMEOUT_SNAP_SEG antes de responder.
            con.setReadTimeout((TIMEOUT_SNAP_SEG + 10) * 1_000);
            try {
                if (con.getResponseCode() != 200) {
                    log.warn("[snapshot] ZLM respondeu {} para o dispositivo {}",
                            con.getResponseCode(), device.getId());
                    return null;
                }
                String tipo = con.getContentType();
                // Em caso de falha o ZLM responde JSON, nao imagem -- gravar isso deixaria um
                // .jpg corrompido na listagem, pior do que nao ter foto.
                if (tipo == null || !tipo.startsWith("image/")) {
                    log.warn("[snapshot] ZLM nao devolveu imagem para o dispositivo {} (content-type: {})",
                            device.getId(), tipo);
                    return null;
                }
                Path temporario = Files.createTempFile(destino.getParent(), "snap-", ".part");
                try (InputStream in = con.getInputStream()) {
                    Files.copy(in, temporario, StandardCopyOption.REPLACE_EXISTING);
                }
                if (Files.size(temporario) < 1024) {
                    Files.deleteIfExists(temporario);
                    log.warn("[snapshot] imagem vazia para o dispositivo {}", device.getId());
                    return null;
                }
                // Move por ultimo: o nginx nunca serve um arquivo pela metade.
                Files.move(temporario, destino, StandardCopyOption.REPLACE_EXISTING);
            } finally {
                con.disconnect();
            }

            String publica = fileDomain + filePrefix + "/snap/" + nome;
            log.info("[snapshot] capturado para o dispositivo {} -> {}", device.getId(), publica);
            return publica;

        } catch (Exception e) {
            log.warn("[snapshot] falha ao capturar a imagem do dispositivo {}: {}",
                    device.getId(), e.getMessage());
            return null;
        }
    }
}
