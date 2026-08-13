#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Polimento pt-BR: corrige strings visiveis em que a substituicao run-a-run deixou a
ordem chinesa ou espaco duplicado.

Sao casos "sanduiche": no original o trecho ASCII fica ENTRE dois runs CJK
(ex. 请输入cron执行表达式, 确认要"+text+""+nome+"任务吗), e a traducao de cada run
isolado nao reordena. Foram localizados varrendo o codigo atual com padroes
suspeitos (Digite <ascii> <Maiuscula>, '"esta/este, espaco duplo em literal).

Idempotente: se a string ja esta corrigida, o par e ignorado.
Rodar DEPOIS de aplicar-traducao.py --alvo frontend.
"""
import os, sys

FE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'ruoyi-qs-nvr-ui')

# arquivo -> lista de (de, para)
FIXES = {
    'src/views/monitor/job/index.vue': [
        ('placeholder="Digite cron Expressão cron"',
         'placeholder="Digite a expressão cron"'),
        ("""'Confirma "' + text + '""' + row.jobName + '"esta tarefa?'""",
         """'Confirma ' + text + ' a tarefa "' + row.jobName + '"?'"""),
        ("""'Confirma a execução imediata de "' + row.jobName + '"esta tarefa?'""",
         """'Confirma a execução imediata da tarefa "' + row.jobName + '"?'"""),
    ],
    'src/views/qs/device/index.vue': [
        ('placeholder="Digite rtsp Endereço"', 'placeholder="Endereço RTSP"'),
        ('placeholder="Digite rtmp Endereço"', 'placeholder="Endereço RTMP"'),
        ("""'Confirma "' + text + '"este dispositivo?'""",
         """'Confirma ' + text + ' este dispositivo?'"""),
    ],
    'src/views/system/role/index.vue': [
        ("""'Confirma "' + text + '""' + row.roleName + '"este perfil?'""",
         """'Confirma ' + text + ' o perfil "' + row.roleName + '"?'"""),
    ],
    'src/views/system/user/index.vue': [
        ("""'Confirma "' + text + '""' + row.userName + '"este usuário?'""",
         """'Confirma ' + text + ' o usuário "' + row.userName + '"?'"""),
    ],
    'src/views/zlm/recordPlan/index.vue': [
        ("""'Confirma "' + text + '"esta programação de gravação?'""",
         """'Confirma ' + text + ' esta programação de gravação?'"""),
    ],
    'src/views/system/user/profile/resetPwd.vue': [
        ("'Entre  6  e  20  caracteres'", "'Entre 6 e 20 caracteres'"),
    ],
    'src/views/tool/build/RightPanel.vue': [
        # formato de data do el-date-picker: 'YYYY 第 ww 周' -> semana ISO
        ("week: 'YYYY na  ww semana'", "week: 'YYYY [Semana] ww'"),
    ],
    'src/views/zlm/mediaServer/index.vue': [
        ("'Reiniciar servidor,Somente o modo  Daemon  permite reiniciar; nos outros o servidor apenas será encerrado. Continuar?'",
         "'Somente o modo Daemon permite reiniciar; nos outros o servidor apenas será encerrado. Continuar?'"),
    ],
    'src/components/Crontab/result.vue': [
        ("'Últimos 100 Dentro do ano há apenas as ' + resultArr.length + ' execuções acima.'",
         "'Nos próximos 100 anos há apenas as ' + resultArr.length + ' execuções acima.'"),
    ],
    'src/utils/generator/config.js': [
        ("tip: 'Envie apenas arquivos de até  2MB  '", "tip: 'Envie apenas arquivos de até 2 MB'"),
    ],
    'src/views/error/404.vue': [
        ('A página que você procura não existe. Verifique se há URL algum erro no endereço, recarregue a página ou navegue por outra área do sistema.',
         'A página que você procura não existe. Confira se a URL está correta, recarregue a página ou navegue por outra área do sistema.'),
    ],
    'src/utils/request.ts': [
        ('message = "Servidor" + message.slice(-3) + "Falha"',
         'message = "Erro " + message.slice(-3) + " no servidor"'),
    ],
}

if __name__ == '__main__':
    total = ja = falta = 0
    for rel, pares in FIXES.items():
        p = os.path.join(FE, rel.replace('/', os.sep))
        if not os.path.exists(p):
            print(f'   [ausente] {rel}')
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
                falta += 1
                print(f'   [nao encontrado] {rel}: {de[:60]}')
        if t != orig:
            open(p, 'w', encoding='utf-8', newline='').write(t)
            print(f'   {rel}: corrigido')
    print(f'\naplicados: {total} | ja corrigidos: {ja} | nao encontrados: {falta}')
    sys.exit(1 if falta else 0)
