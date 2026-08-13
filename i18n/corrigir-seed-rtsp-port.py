#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""
Acerta os INSERT posicionais de qs_device depois da inclusao da coluna rtsp_port.

MOTIVO (BUGS-ENCONTRADOS B-031): add-rtsp-port.py acrescentou `rtsp_port` ao
CREATE TABLE de qs_device, na 6a posicao (logo depois de `port`). Os INSERT do seed nao
listam colunas -- sao posicionais -- entao passaram a ter um valor a menos que a tabela.
Em banco JA criado nada acontece; em instalacao nova o MySQL aborta com

    ERROR 1136 (21S01) at line 456: Column count doesn't match value count at row 1

e, como o entrypoint do MySQL para no primeiro erro, o 02-ry-config.sql nem roda. O Nacos
sobe sem schema e morre em laco com "No DataSource set", derrubando toda a stack. Foi
exatamente o que aconteceu na primeira subida na maquina nova.

O valor inserido e 554 (a porta RTSP padrao), coerente com o DEFAULT da coluna.

O parser respeita string entre aspas simples, escape '' e barra invertida, para nao contar
virgula que esteja dentro de texto. Idempotente: se a contagem ja bate, nao mexe.
"""
import os
import re
import sys

WS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SQL = os.path.join(WS, 'ruoyi-qs-nvr', 'sql', 'ry-cloud.sql')

TABELA = 'qs_device'
POSICAO = 6      # 1-based: id, device_code, device_name, ip_address, port, rtsp_port
VALOR = '554'


def colunas_do_create(texto, tabela):
    """Nomes de coluna do CREATE TABLE, na ordem de declaracao."""
    m = re.search(r'CREATE TABLE `%s`\s*\((.*?)\n\) ENGINE' % re.escape(tabela), texto, re.S)
    if not m:
        return None
    cols = []
    for linha in m.group(1).splitlines():
        c = re.match(r'\s+`(\w+)`\s', linha)
        if c:
            cols.append(c.group(1))
    return cols


def fatiar_valores(s):
    """Divide a lista de valores de um VALUES (...) nos separadores de nivel superior."""
    partes, atual, prof, i = [], [], 0, 0
    aspas = False
    while i < len(s):
        ch = s[i]
        if aspas:
            if ch == '\\':                      # \' e \\ dentro de string
                atual.append(ch)
                i += 1
                if i < len(s):
                    atual.append(s[i])
                    i += 1
                continue
            if ch == "'":
                if i + 1 < len(s) and s[i + 1] == "'":   # '' escapado
                    atual.append("''")
                    i += 2
                    continue
                aspas = False
            atual.append(ch)
        else:
            if ch == "'":
                aspas = True
                atual.append(ch)
            elif ch in '([':
                prof += 1
                atual.append(ch)
            elif ch in ')]':
                prof -= 1
                atual.append(ch)
            elif ch == ',' and prof == 0:
                partes.append(''.join(atual))
                atual = []
            else:
                atual.append(ch)
        i += 1
    partes.append(''.join(atual))
    return partes


def main():
    if not os.path.exists(SQL):
        print('[ausente] ' + SQL, file=sys.stderr)
        return 1

    texto = open(SQL, encoding='utf-8', newline='').read()
    cols = colunas_do_create(texto, TABELA)
    if not cols:
        print('[sem ancora] CREATE TABLE `%s` nao encontrado' % TABELA, file=sys.stderr)
        return 1
    esperado = len(cols)
    if cols[POSICAO - 1] != 'rtsp_port':
        print('[inesperado] coluna %d e `%s`, nao `rtsp_port` -- abortando'
              % (POSICAO, cols[POSICAO - 1]), file=sys.stderr)
        return 1
    print('  qs_device tem %d colunas; rtsp_port e a %da' % (esperado, POSICAO))

    # Cada INSERT pode trazer varias tuplas: VALUES (..), (..);
    padrao = re.compile(r'(INSERT INTO `%s` VALUES\s*)(.*?);' % re.escape(TABELA), re.S)
    ajustados = ok = 0

    def trata_insert(m):
        nonlocal ajustados, ok
        cabeca, corpo = m.group(1), m.group(2)
        # separa as tuplas de nivel superior
        tuplas = fatiar_valores(corpo)
        novas = []
        for t in tuplas:
            bruto = t.strip()
            interno = re.match(r'^\((.*)\)$', bruto, re.S)
            if not interno:
                novas.append(t)
                continue
            valores = fatiar_valores(interno.group(1))
            if len(valores) == esperado:
                ok += 1
                novas.append(t)
                continue
            if len(valores) == esperado - 1:
                valores.insert(POSICAO - 1, ' ' + VALOR)
                ajustados += 1
                novas.append(re.sub(r'^(\s*)\(.*\)$', r'\1(' + ','.join(valores) + ')',
                                    t, flags=re.S))
                continue
            print('  [aviso] tupla com %d valores (esperado %d) -- nao alterada'
                  % (len(valores), esperado))
            novas.append(t)
        return cabeca + ','.join(novas) + ';'

    novo = padrao.sub(trata_insert, texto)
    if ajustados:
        open(SQL, 'w', encoding='utf-8', newline='').write(novo)
    print('  tuplas ajustadas: %d | ja corretas: %d' % (ajustados, ok))
    return 0


if __name__ == '__main__':
    sys.exit(main())
