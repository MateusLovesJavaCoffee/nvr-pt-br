#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Gera infra/mysql-init/ a partir dos SQL traduzidos do backend.

Os dumps do repositorio (sql/ry-cloud.sql, sql/ry-config.sql) NAO criam o banco
nem tem `USE` — o dump do Navicat assume que o schema ja existe. O MySQL do Docker
executa /docker-entrypoint-initdb.d/*.sql em ordem alfabetica contra o banco default,
entao aqui geramos os wrappers com CREATE DATABASE + USE.

Rodar sempre depois de i18n/aplicar-traducao.py --alvo sql.
"""
import os, shutil

# IP que vai DENTRO das URLs entregues ao navegador (FLV/HLS). Precisa ser um endereco
# que o navegador do operador resolva -- nao 'zlmediakit' (nome interno do Docker) nem
# 127.0.0.1 (quebraria o acesso de outra maquina). E o unico valor a trocar ao migrar de
# host; mantenha igual ao MEDIA_STREAM_IP de infra/.env. Ver DECISION-LOG D-047.
HOST_IP = os.environ.get('MEDIA_STREAM_IP', '172.25.0.38')

HERE = os.path.dirname(os.path.abspath(__file__))
WS = os.path.dirname(HERE)
SQL = os.path.join(WS, 'ruoyi-qs-nvr', 'sql')
OUT = os.path.join(HERE, 'mysql-init')

os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    os.remove(os.path.join(OUT, f))

with open(os.path.join(OUT, '00-create-databases.sql'), 'w', encoding='utf-8', newline='\n') as f:
    f.write("""-- Gerado por infra/gerar-init.py
CREATE DATABASE IF NOT EXISTS `ry-cloud`  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS `ry-config` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS `ry-seata`  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
""")

for src, dst, db in [('ry-cloud.sql', '01-ry-cloud.sql', 'ry-cloud'),
                     ('ry-config.sql', '02-ry-config.sql', 'ry-config')]:
    body = open(os.path.join(SQL, src), encoding='utf-8', newline='').read()
    with open(os.path.join(OUT, dst), 'w', encoding='utf-8', newline='') as f:
        f.write('USE `%s`;\n' % db)
        f.write(body)
    print(f'{dst}: {len(body.splitlines())} linhas (USE `{db}`)')

# Ajustes SO de ambiente local — nao entram nos SQL versionados do repositorio.
with open(os.path.join(OUT, '03-ambiente-local.sql'), 'w', encoding='utf-8', newline='\n') as f:
    f.write(f"""-- Gerado por infra/gerar-init.py — ajustes exclusivos do ambiente local de validacao.
-- Nao fazem parte da traducao; apenas apontam o seed para os containers desta maquina.
USE `ry-cloud`;

-- O seed vem com o ZLMediaKit em 192.168.31.12 (rede do autor original).
-- Aqui: container publicado em 127.0.0.1:8092, hook de volta para o host.
UPDATE `zlm_media_server`
   SET `ip`             = 'zlmediakit',
       `sdp_ip`         = '{HOST_IP}',
       `stream_ip`      = '{HOST_IP}',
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
""")
print('03-ambiente-local.sql gerado')
print('\n[ok] arquivos em', OUT)
for f in sorted(os.listdir(OUT)):
    print('   ', f, os.path.getsize(os.path.join(OUT, f)), 'bytes')
