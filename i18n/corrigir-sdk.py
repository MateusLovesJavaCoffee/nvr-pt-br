#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Correcoes nos modulos de SDK, encontradas com os dispositivos reais em operacao.

1) BUG REAL (B-015): a URL RTSP e montada concatenando usuario e senha sem
   codificacao percentual. A senha do ambiente do cliente contem '@', o que produz
   rtsp://admin:rfw280205@@172.25.253.108:554/... e quebra o parse do RTSP em
   qualquer consumidor (inclusive o ZLMediaKit ao puxar o stream).
   Correcao: codificar userinfo com URLEncoder e trocar '+' por '%20'.

2) Duas mensagens que ficaram malformadas na traducao por run
   (o original intercala ASCII/estrutura entre trechos CJK).

Idempotente.
"""
import os, sys

BE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'ruoyi-qs-nvr')

HAIKANG = 'ruoyi-modules/ruoyi-haikang/src/main/java/com/ruoyi/haikang/service/impl/HaiKangServiceImpl.java'
DAHUA = 'ruoyi-modules/ruoyi-dahua/src/main/java/com/ruoyi/dahua/service/impl/DaHuaServiceImpl.java'

# helper injetado uma vez por classe
HELPER = '''
    /**
     * Codifica usuario/senha para uso em userinfo de URL RTSP.
     * Sem isso, senha com '@' ou ':' quebra o parse da URL (ver BUGS-ENCONTRADOS B-015).
     */
    private static String encodeUserInfo(String valor) {
        if (valor == null) {
            return "";
        }
        try {
            return java.net.URLEncoder.encode(valor, java.nio.charset.StandardCharsets.UTF_8)
                    .replace("+", "%20");
        } catch (Exception e) {
            return valor;
        }
    }
'''

FIXES = [
    (HAIKANG, [
        # 1) URL RTSP com userinfo codificado
        ('String rtspUrl = String.format("rtsp://%s:%s@%s:554/Streaming/Channels/%02d01", \n'
         '                device.getUserName(), device.getPassword(), device.getIpAddress(), channelId);',
         'String rtspUrl = String.format("rtsp://%s:%s@%s:554/Streaming/Channels/%02d01", \n'
         '                encodeUserInfo(device.getUserName()), encodeUserInfo(device.getPassword()),\n'
         '                device.getIpAddress(), channelId);'),
        # 2) mensagem malformada
        ('String errorMsg = "todos os canais tenta testa Snapshot médio Falha";',
         'String errorMsg = "Falha ao capturar imagem em todos os canais";'),
    ]),
    (DAHUA, [
        ('String baseUrl = "rtsp://" + device.getUserName() + ":" + device.getPassword() '
         '+ "@" + device.getIpAddress() + ":554";',
         'String baseUrl = "rtsp://" + encodeUserInfo(device.getUserName()) + ":" '
         '+ encodeUserInfo(device.getPassword()) + "@" + device.getIpAddress() + ":554";'),
        ('mainUrl.setDescription("Stream principal real h Ao vivo");',
         'mainUrl.setDescription("Stream principal ao vivo");'),
    ]),
]


def injetar_helper(txt):
    if 'private static String encodeUserInfo(' in txt:
        return txt, False
    # insere antes da ultima chave de fechamento da classe
    i = txt.rstrip().rfind('}')
    if i < 0:
        return txt, False
    return txt[:i] + HELPER + txt[i:], True


if __name__ == '__main__':
    total = ja = falta = 0
    for rel, pares in FIXES:
        p = os.path.join(BE, rel.replace('/', os.sep))
        if not os.path.exists(p):
            print(f'   [ausente] {rel}')
            falta += 1
            continue
        t = open(p, encoding='utf-8', newline='').read()
        orig = t
        for de, para in pares:
            if de in t:
                t = t.replace(de, para)
                total += 1
            elif para in t:
                ja += 1
            else:
                print(f'   [nao encontrado] {rel}:\n      {de[:90]}')
                falta += 1
        t, add = injetar_helper(t)
        if add:
            print(f'   {rel}: helper encodeUserInfo injetado')
        if t != orig:
            open(p, 'w', encoding='utf-8', newline='').write(t)
            print(f'   {rel}: atualizado')
    print(f'\naplicados: {total} | ja aplicados: {ja} | nao encontrados: {falta}')
    sys.exit(1 if falta else 0)
