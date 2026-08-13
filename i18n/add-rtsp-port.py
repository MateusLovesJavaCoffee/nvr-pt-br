#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""
Adiciona a porta RTSP ao cadastro de dispositivo e libera a porta de servico (B-018).

MOTIVO: a porta RTSP estava fixada em 554 no codigo e nao havia campo para ela; a porta de
SERVICO do SDK vinha desabilitada no formulario, sempre enviando o padrao (8000 Hikvision,
37777 Dahua). No ambiente do cliente nenhuma das duas coincide com o padrao:

  NVR Hikvision      servico 7730   RTSP 7732
  Camera Hikvision   servico 8000   RTSP  554
  Intelbras/Dahua    servico 37777  RTSP 37755

Camadas alteradas:
  1. Entidade     QsDevice.rtspPort
  2. Mapper XML   resultMap + select + insert + update
  3. SQL de seed  coluna qs_device.rtsp_port (default 554)
  4. Servicos SDK usam getRtspPort() com fallback 554
  5. Frontend     campo "Porta RTSP" e porta de servico editavel

Idempotente e tolerante a CRLF.
"""
import os, re, sys

WS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BE = os.path.join(WS, 'ruoyi-qs-nvr')
FE = os.path.join(WS, 'ruoyi-qs-nvr-ui')

ENTIDADE = 'ruoyi-api/ruoyi-api-qs/src/main/java/com/ruoyi/qs/api/domain/QsDevice.java'
MAPPER = 'ruoyi-modules/ruoyi-qs/src/main/resources/mapper/qs/QsDeviceMapper.xml'
SQL = 'sql/ry-cloud.sql'
HAIKANG = 'ruoyi-modules/ruoyi-haikang/src/main/java/com/ruoyi/haikang/service/impl/HaiKangServiceImpl.java'
DAHUA = 'ruoyi-modules/ruoyi-dahua/src/main/java/com/ruoyi/dahua/service/impl/DaHuaServiceImpl.java'
VUE = 'src/views/qs/device/index.vue'

acoes = []


def edita(base, rel, fn):
    p = os.path.join(base, rel.replace('/', os.sep))
    if not os.path.exists(p):
        acoes.append('[ausente] ' + rel)
        return
    t = open(p, encoding='utf-8', newline='').read()
    novo = fn(t)
    if novo is None:
        acoes.append('[sem ancora] ' + rel)
        return
    if novo == t:
        acoes.append('[ja aplicado] ' + rel)
        return
    open(p, 'w', encoding='utf-8', newline='').write(novo)
    acoes.append('[ok] ' + rel)


def f_entidade(t):
    if 'rtspPort' in t:
        return t
    m = re.search(r'( *private Integer port;\r?\n)', t)
    if not m:
        return None
    nl = '\r\n' if m.group(1).endswith('\r\n') else '\n'
    add = (m.group(1) + nl
           + '    /** Porta RTSP (padrao 554). Separada da porta de servico do SDK: em' + nl
           + '     *  gravadores a porta RTSP costuma ser outra. Ver BUGS-ENCONTRADOS B-018. */' + nl
           + '    private Integer rtspPort;' + nl)
    return t.replace(m.group(1), add, 1)


def f_mapper(t):
    if 'rtsp_port' in t:
        return t
    nl = '\r\n' if '\r\n' in t else '\n'
    pares = [
        (r'( *<result property="port" column="port"/>\r?\n)',
         '        <result property="rtspPort" column="rtsp_port"/>'),
        (r'( +port,\r?\n)',
         '               rtsp_port,'),
        (r'( *<if test="port != null">port,</if>\r?\n)',
         '            <if test="rtspPort != null">rtsp_port,</if>'),
        (r'( *<if test="port != null">#\{port\},</if>\r?\n)',
         '            <if test="rtspPort != null">#{rtspPort},</if>'),
        (r'( *<if test="port != null">port = #\{port\},</if>\r?\n)',
         '            <if test="rtspPort != null">rtsp_port = #{rtspPort},</if>'),
    ]
    n = 0
    for rx, add in pares:
        m = re.search(rx, t)
        if m:
            t = t.replace(m.group(1), m.group(1) + add + nl, 1)
            n += 1
    return t if n == 5 else None


def f_sql(t):
    i = t.find('CREATE TABLE `qs_device`')
    if i < 0:
        return None
    m_end = re.search(r'\r?\n\) ENGINE', t[i:])
    if not m_end:
        return None
    fim = i + m_end.start()
    bloco = t[i:fim]
    if '`rtsp_port`' in bloco:
        return t
    mp = re.search(r"( *`port` int\(10\)[^\r\n]*\r?\n)", bloco)
    if not mp:
        return None
    nl = '\r\n' if mp.group(1).endswith('\r\n') else '\n'
    add = mp.group(1) + "  `rtsp_port` int(11) NULL DEFAULT 554 COMMENT 'Porta RTSP'," + nl
    return t[:i] + bloco.replace(mp.group(1), add, 1) + t[fim:]


def f_haikang(t):
    if 'rtspPortHik' in t:
        return t
    alvo = 'String rtspUrl = String.format("rtsp://%s:%s@%s:554/Streaming/Channels/%02d01", '
    if alvo not in t:
        return None
    novo = ('int rtspPortHik = (device.getRtspPort() != null && device.getRtspPort() > 0)\n'
            '                    ? device.getRtspPort() : 554;\n'
            '            String rtspUrl = String.format("rtsp://%s:%s@%s:%d/Streaming/Channels/%02d01", ')
    t = t.replace(alvo, novo, 1)
    velho_args = ('encodeUserInfo(device.getUserName()), encodeUserInfo(device.getPassword()),\n'
                  '                device.getIpAddress(), channelId);')
    novo_args = ('encodeUserInfo(device.getUserName()), encodeUserInfo(device.getPassword()),\n'
                 '                device.getIpAddress(), rtspPortHik, channelId);')
    if velho_args in t:
        t = t.replace(velho_args, novo_args, 1)
    return t


def f_dahua(t):
    if 'rtspPortDh' in t:
        return t
    alvo = ('String baseUrl = "rtsp://" + encodeUserInfo(device.getUserName()) + ":" '
            '+ encodeUserInfo(device.getPassword()) + "@" + device.getIpAddress() + ":554";')
    if alvo not in t:
        return None
    novo = ('int rtspPortDh = (device.getRtspPort() != null && device.getRtspPort() > 0)\n'
            '                        ? device.getRtspPort() : 554;\n'
            '                String baseUrl = "rtsp://" + encodeUserInfo(device.getUserName()) + ":" '
            '+ encodeUserInfo(device.getPassword()) + "@" + device.getIpAddress() + ":" + rtspPortDh;')
    return t.replace(alvo, novo, 1)


def f_vue(t):
    out = t
    velho = ('<el-input v-model="form.port" placeholder="Digite a porta" disabled '
             ':maxlength="10" show-word-limit/>')
    novo = ('<el-input v-model="form.port" placeholder="Digite a porta de serviço" '
            ':maxlength="10" show-word-limit/>')
    if velho in out:
        out = out.replace(velho, novo, 1)
    if 'form.rtspPort' not in out:
        anchor = ('                <el-form-item label="Tipo de conexão" prop="onlineType" '
                  "v-if=\"form.type === '9'\">")
        if anchor not in out:
            return None
        campo = ('                <el-form-item label="Porta RTSP" prop="rtspPort" '
                 "v-if=\"form.type === '7' || form.type === '8' || form.type === '9'\">\n"
                 '                  <el-input v-model="form.rtspPort" '
                 'placeholder="Porta RTSP (padrão 554)" :maxlength="10" show-word-limit/>\n'
                 '                </el-form-item>\n')
        out = out.replace(anchor, campo + anchor, 1)
    if 'rtspPort: null' not in out:
        out = out.replace('    port: null,\n', '    port: null,\n    rtspPort: null,\n', 1)
    if "form.value.rtspPort = '554'" not in out:
        out = out.replace("    form.value.port = '8000';\n",
                          "    form.value.port = '8000';\n    form.value.rtspPort = '554';\n", 1)
        out = out.replace("    form.value.port = '37777';\n",
                          "    form.value.port = '37777';\n    form.value.rtspPort = '554';\n", 1)
    return out


if __name__ == '__main__':
    edita(BE, ENTIDADE, f_entidade)
    edita(BE, MAPPER, f_mapper)
    edita(BE, SQL, f_sql)
    edita(BE, HAIKANG, f_haikang)
    edita(BE, DAHUA, f_dahua)
    edita(FE, VUE, f_vue)
    for a in acoes:
        print('  ' + a)
    ruim = [a for a in acoes if a.startswith('[sem ancora]') or a.startswith('[ausente]')]
    sys.exit(1 if ruim else 0)
