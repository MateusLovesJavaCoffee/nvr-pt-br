#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Mensagens dos modulos de SDK que sairam com ordem chinesa (padrao sanduiche).

Observadas com os dispositivos reais em operacao, ex.:
  {"msg":"dispositivos Dahua não login, IP:172.25.0.28","code":500}

O original e 大华设备未登录，IP: — a traducao run-a-run nao reordena "nao logado".

Idempotente. Rodar depois de traduzir-backend.py.
"""
import os, sys

BE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'ruoyi-qs-nvr')

SDK_DIRS = ['ruoyi-modules/ruoyi-haikang', 'ruoyi-modules/ruoyi-dahua',
            'ruoyi-modules/ruoyi-onvif', 'ruoyi-modules/ruoyi-haikang-isup',
            'ruoyi-modules/ruoyi-zlm']

PARES = [
    ('"dispositivos Dahua não login, IP:"', '"Dispositivo Dahua não conectado. IP: "'),
    ('"dispositivos Dahua não login"', '"Dispositivo Dahua não conectado"'),
    ('"dispositivo Hikvision não login, IP:"', '"Dispositivo Hikvision não conectado. IP: "'),
    ('"dispositivo Hikvision não login"', '"Dispositivo Hikvision não conectado"'),
    ('"Dispositivo não login, IP:"', '"Dispositivo não conectado. IP: "'),
    ('"Dispositivo não login"', '"Dispositivo não conectado"'),
    ('"Stream secundário real h Ao vivo"', '"Stream secundário ao vivo"'),
    ('"Stream principal real h Ao vivo"', '"Stream principal ao vivo"'),
    ('"todos os canais tenta testa Snapshot médio Falha"',
     '"Falha ao capturar imagem em todos os canais"'),
    # Frases longas que a composicao deixou meio traduzidas (o original intercala
    # estrutura ASCII entre trechos CJK, ver DECISION-LOG D-035).
    ('"CPU ocupa usa 率 太 Alta ， excede passou 85%"',
     '"Uso de CPU muito alto (acima de 85%)"'),
    ('"Parâmetro Erro ，SDK endpoint para entrada O valor ou 输 sai Parâmetro para vazio"',
     '"Parâmetro inválido: entrada ou saída do SDK está vazia"'),
    ('"缓 冲 área 太 pequeno ， conecta recebe Dispositivos 据 缓 冲 área ou armazena coloca imagem 缓 冲 área não suficiente"',
     '"Buffer pequeno demais para receber os dados do dispositivo ou armazenar a imagem"'),
    ('"硬 item Erro ， por exemplo texto 口 死 remove"',
     '"Falha de hardware (por exemplo, porta serial travada)"'),
    ('"硬 item Normal"', '"Hardware normal"'),
    ('"sem 法 obtém o bitrate"', '"Não foi possível obter o bitrate"'),
    ('"sem 输 sai"', '"Sem saída"'),
    ('"无可用的节点"', '"Nenhum servidor de mídia disponível"'),
    ('"点播失败， redis缓存streamId等于null"',
     '"Falha ao iniciar o stream: streamId nulo no cache do Redis"'),
    ('"获取端口或者ssrc失败"', '"Falha ao obter a porta ou o SSRC"'),
    # 'null' colado no fim da mensagem: o original termina em CJK e o id vem concatenado
    ('"Falha ao obter as informações do dispositivo" + streamPullPlay.getDeviceId()',
     '"Falha ao obter as informações do dispositivo. id: " + streamPullPlay.getDeviceId()'),
    # Mensagens do modulo zlm que aparecem na tela ao vivo (ver dic-16 e B-021).
    ('"设备不在线"', '"Dispositivo offline: "'),
    ('"设备不存在 id:"', '"Dispositivo não encontrado. id: "'),
    ('"设备不存在 id："', '"Dispositivo não encontrado. id: "'),
    ('"设备不存在"', '"Dispositivo não encontrado"'),
    ('"设备ID不可为NULL"', '"O ID do dispositivo é obrigatório"'),
    ('"获取设备信息失败"', '"Falha ao obter as informações do dispositivo"'),
    ('"更新设备失败"', '"Falha ao atualizar o dispositivo"'),
    ('"播放失败"', '"Falha ao reproduzir"'),
    ('"代理节点不存在"', '"Nó de proxy não encontrado"'),
    ('"开启RTPServer失败"', '"Falha ao abrir o servidor RTP"'),
    ('"app参数不能为空"', '"O parâmetro app é obrigatório"'),
    ('"stream参数不能为空"', '"O parâmetro stream é obrigatório"'),
    ('"mediaServerId参数不能为空"', '"O parâmetro mediaServerId é obrigatório"'),
    ('"直播流接入类型不对，应当是PUSH"', '"Tipo de conexão inválido: deveria ser PUSH"'),
    ('"获取GB28181设备信息失败"', '"Falha ao obter as informações do dispositivo GB28181"'),
    ('"获取JT1078设备信息失败"', '"Falha ao obter as informações do dispositivo JT1078"'),
    ('" 删除失败"', '" falha ao excluir"'),
    ('"gb28181 国标设备不存在 id:"', '"Dispositivo GB28181 não encontrado. id: "'),
    ('"gb28181 获取设备通道失败不存在 gbDeviceId:"', '"Falha ao obter o canal GB28181. gbDeviceId: "'),
    ('"jt1078 设备不存在 mobileNo:"', '"Dispositivo JT1078 não encontrado. mobileNo: "'),
    ('"jt1078 设备不存在 mobileNo："', '"Dispositivo JT1078 não encontrado. mobileNo: "'),
    ('"关闭RTP Server 失败: "', '"Falha ao fechar o servidor RTP: "'),
    ('"开始时间"', '"Início"'),
    ('"结束时间"', '"Fim"'),
    ('"录像不存在"', '"Gravação não encontrada"'),
    ('"推流鉴权失败： 缺少必要参数：sign=md5"',
     '"Falha na autenticação do envio de stream: falta o parâmetro sign=md5"'),
    ('"推流鉴权失败： 缺少必要参数：sign=md5(user表的pushKey)"',
     '"Falha na autenticação do envio de stream: falta o parâmetro sign=md5(pushKey do usuário)"'),
    ('"获取负载最低的节点时无在线节点"', '"Nenhum servidor de mídia online"'),
    ('"设备id"', '"ID do dispositivo"'),
    ('"，未找到对应的实现类"', '" não tem implementação correspondente"'),
]

if __name__ == '__main__':
    arquivos = trocas = 0
    for d in SDK_DIRS:
        base = os.path.join(BE, d.replace('/', os.sep))
        if not os.path.isdir(base):
            continue
        for dp, dn, fs in os.walk(base):
            for fn in fs:
                if not fn.endswith('.java'):
                    continue
                fp = os.path.join(dp, fn)
                t = open(fp, encoding='utf-8', newline='').read()
                orig = t
                for de, para in PARES:
                    if de in t:
                        trocas += t.count(de)
                        t = t.replace(de, para)
                if t != orig:
                    open(fp, 'w', encoding='utf-8', newline='').write(t)
                    arquivos += 1
                    print('   ' + os.path.relpath(fp, BE).replace(os.sep, '/'))
    print(f'\narquivos: {arquivos} | substituicoes: {trocas}')
