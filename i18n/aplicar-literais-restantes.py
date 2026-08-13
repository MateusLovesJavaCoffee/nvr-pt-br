#!/usr/bin/env python3
# -*- coding: utf-8 -*-
r"""
Aplica dic-17-literais-restantes.json aos literais de string do backend.

MOTIVO: os grupos B1-B8 casavam formas especificas de chamada
(`throw new RuntimeException("...")`, `R.fail("...")`, `AjaxResult.error("...")`). Ficaram
de fora literais em outras formas -- `Assert.notNull(x, "...")`, concatenacao dentro de
`return`, anotacao `@Tag`/`@Operation` do springdoc e descricao de enum. Eram 282 ocorrencias
em 152 literais distintos, medidos por scratchpad/medir_cjk.py.

SEGURANCA DO ALCANCE: substitui somente DENTRO de literal entre aspas duplas, e NUNCA em
linha que contenha chamada de log. Log em chines foi decisao de escopo desde o inicio (o alvo
e o que o operador le, nao o diagnostico do desenvolvedor) e mexer nisso agora inflaria o
diff sem beneficio.

A ordem de aplicacao vai do literal mais longo para o mais curto: sem isso, "失败，"
quebraria "'失败，登录账号已存在" pela metade.

Idempotente. Nao escreve arquivo que nao mudou.
"""
import glob
import json
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
WS = os.path.dirname(AQUI)
DIC = os.path.join(AQUI, 'dic-17-literais-restantes.json')

MODULOS = ('qs', 'zlm', 'haikang', 'dahua', 'onvif', 'job', 'system',
           'gb28181', 'jt1078', 'haikang-isup')

CJK = re.compile(r'[一-鿿]')
LOG = re.compile(r'\b(?:log|logger)\.(?:trace|debug|info|warn|error)\s*\(|System\.(?:out|err)\.print')
LITERAL = re.compile(r'"(?:[^"\\\n]|\\.)*"')


def carregar():
    with open(DIC, encoding='utf-8') as f:
        d = json.load(f)
    d.pop('_nota', None)
    # do mais longo para o mais curto, senao um fragmento curto quebra um longo
    return sorted(d.items(), key=lambda kv: -len(kv[0]))


def main():
    pares = carregar()
    print('  entradas no dicionario: %d' % len(pares))

    arquivos = []
    for m in MODULOS:
        for sub in ('service', 'controller', 'api'):
            arquivos += glob.glob(
                os.path.join(WS, 'ruoyi-qs-nvr', 'ruoyi-modules', 'ruoyi-%s' % m,
                             'src', 'main', 'java', 'com', 'ruoyi', '*', sub, '**', '*.java'),
                recursive=True)

    tocados = trocas = 0
    for p in sorted(set(arquivos)):
        texto = open(p, encoding='utf-8', newline='').read()
        if not CJK.search(texto):
            continue
        original = texto
        n_arq = 0

        saida = []
        for linha in texto.splitlines(keepends=True):
            if not CJK.search(linha) or LOG.search(linha):
                saida.append(linha)
                continue

            def troca_literal(m):
                nonlocal n_arq
                lit = m.group(0)
                if not CJK.search(lit):
                    return lit
                novo = lit
                for de, para in pares:
                    if de and de in novo:
                        n_arq += novo.count(de)
                        novo = novo.replace(de, para)
                return novo

            saida.append(LITERAL.sub(troca_literal, linha))

        texto = ''.join(saida)
        if texto != original:
            open(p, 'w', encoding='utf-8', newline='').write(texto)
            tocados += 1
            trocas += n_arq
            print('   %-58s %d' % (os.path.relpath(p, WS).replace(os.sep, '/')[-58:], n_arq))

    print()
    print('  arquivos alterados: %d | substituicoes: %d' % (tocados, trocas))
    return 0


if __name__ == '__main__':
    sys.exit(main())
