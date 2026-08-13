-- Gerado por infra/gerar-init.py — ajustes exclusivos do ambiente local de validacao.
-- Nao fazem parte da traducao; apenas apontam o seed para os containers desta maquina.
USE `ry-cloud`;

-- O seed vem com o ZLMediaKit em 192.168.31.12 (rede do autor original).
-- Aqui: container publicado em 127.0.0.1:8092, hook de volta para o host.
UPDATE `zlm_media_server`
   SET `ip`             = 'zlmediakit',
       `sdp_ip`         = '172.25.0.38',
       `stream_ip`      = '172.25.0.38',
       `hook_ip`        = 'gateway',
       `http_port`      = 8092,
       `http_ssl_port`  = 8443,
       `rtmp_port`      = 1935,
       `rtsp_port`      = 554,
       `rtp_proxy_port` = 10000,
       `record_assist_port` = 0
 WHERE `id` = 'hxkj_zlm';

-- Nacos: o dump aponta a datasource dos modulos para localhost:3306, que e o que
-- vale ao rodar os jars no host. Nada a alterar.
