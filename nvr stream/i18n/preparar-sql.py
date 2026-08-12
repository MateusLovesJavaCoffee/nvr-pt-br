#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Prepara os scripts SQL de seed antes da traducao (ver DECISION-LOG D-012 e D-013).

  1. Remove os INSERT de dados transacionais de desenvolvimento
     (sys_oper_log, sys_logininfor, sys_job_log, gen_table, gen_table_column,
      his_config_info) — sao logs do autor original, contem dados pessoais reais
      e nao sao seed de produto.
  2. Normaliza os usuarios seed: nick_name em PT-BR, sem nome proprio chines.

Idempotente. Rodar ANTES de aplicar-traducao.py --alvo sql.
"""
import os, re, sys

BASE = os.path.dirname(os.path.abspath(__file__))
BE = os.path.join(os.path.dirname(BASE), 'ruoyi-qs-nvr')

PURGE = ['sys_oper_log', 'sys_logininfor', 'sys_job_log', 'gen_table_column', 'gen_table']
PURGE_CFG = ['his_config_info']

def purge(path, tables):
    txt = open(path, encoding='utf-8', newline='').read()
    lines = txt.split('\n')
    out, removed = [], {t: 0 for t in tables}
    for ln in lines:
        m = re.match(r"INSERT INTO `?([a-z_0-9]+)`?", ln.strip(), re.I)
        if m and m.group(1) in tables:
            removed[m.group(1)] += 1
            continue
        out.append(ln)
    open(path, 'w', encoding='utf-8', newline='').write('\n'.join(out))
    return removed

def fix_users(path):
    txt = open(path, encoding='utf-8', newline='').read()
    before = txt
    # admin: nick_name 若依 -> Administrador ; remark 管理员 -> Administrador do sistema
    txt = txt.replace(
        "INSERT INTO `sys_user` VALUES (1, 103, 'admin', '若依',",
        "INSERT INTO `sys_user` VALUES (1, 103, 'admin', 'Administrador',")
    # segundo usuario: ry/若依/测试员 -> qsnvr/Usuario de teste
    txt = txt.replace(
        "INSERT INTO `sys_user` VALUES (2, 105, 'ry', '若依',",
        "INSERT INTO `sys_user` VALUES (2, 105, 'qsnvr', 'Usuário de teste',")
    open(path, 'w', encoding='utf-8', newline='').write(txt)
    return txt != before

def fix_notice(path):
    """sys_notice.notice_content e longblob — o dump do Navicat grava o conteudo como
    literal hexadecimal (0x3C703E...), invisivel para o grep CJK e para o tradutor.
    Decodifica, traduz o HTML e regrava em hexadecimal."""
    txt = open(path, encoding='utf-8', newline='').read()
    NOVO = ('<p>Sistema de monitoramento por vídeo QS NVR — plataforma NVR baseada em '
            'RuoYi-Cloud, com suporte a RTSP, RTMP, ONVIF, SDK Hikvision, ISUP Hikvision, '
            'SDK Dahua, GB28181, JT808 e JT1078.</p>')
    hexnovo = '0x' + NOVO.encode('utf-8').hex().upper()
    out, n = [], 0
    for ln in txt.split('\n'):
        if ln.startswith('INSERT INTO `sys_notice` VALUES'):
            new = re.sub(r'0x[0-9A-Fa-f]{20,}', hexnovo, ln)
            if new != ln:
                n += 1
            out.append(new)
        else:
            out.append(ln)
    open(path, 'w', encoding='utf-8', newline='').write('\n'.join(out))
    return n


if __name__ == '__main__':
    cloud = os.path.join(BE, 'sql', 'ry-cloud.sql')
    cfg = os.path.join(BE, 'sql', 'ry-config.sql')
    r = purge(cloud, PURGE)
    print('ry-cloud.sql — INSERT removidos:')
    for t, n in r.items():
        print(f'   {t:20} {n}')
    r2 = purge(cfg, PURGE_CFG)
    print('ry-config.sql — INSERT removidos:')
    for t, n in r2.items():
        print(f'   {t:20} {n}')
    print('usuarios seed normalizados:', fix_users(cloud))
    print('sys_notice (blob hex) reescrito:', fix_notice(cloud), 'linha(s)')
