#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Ajustes de layout do frontend para os rotulos pt-BR (Fase 4). Rodar depois de
aplicar-traducao.py --alvo frontend e edicoes-manuais.py.

  A) label-width dimensionado para <=5 ideogramas -> ampliado (D-021)
  B) width de el-table-column ampliado ate um teto, NUNCA encolhido (D-029)
  C) show-overflow-tooltip nas colunas de dado simples

As regras CSS que acompanham estao em src/assets/styles/pt-br.scss e a largura da
sidebar em src/assets/styles/variables.module.scss (D-028).

Idempotente.
"""
import os, re, sys

FE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                  'ruoyi-qs-nvr-ui', 'src')
dry = '--dry-run' in sys.argv

# ----------------------------------------------------------------- A) label-width
MAP = {68: 108, 70: 110, 80: 120, 85: 128, 90: 136, 100: 150}
RX_LW = re.compile(r'label-width="(\d+)px"')

def label_widths():
    changed = total = 0
    for dp, dn, fs in os.walk(FE):
        for fn in fs:
            if not fn.endswith(('.vue', '.ts', '.js')):
                continue
            p = os.path.join(dp, fn)
            t = open(p, encoding='utf-8', newline='').read()
            if 'label-width' not in t:
                continue
            cnt = [0]
            def repl(m):
                v = int(m.group(1))
                if v in MAP:
                    cnt[0] += 1
                    return 'label-width="%dpx"' % MAP[v]
                return m.group(0)
            new = RX_LW.sub(repl, t)
            if new != t:
                changed += 1
                total += cnt[0]
                if not dry:
                    open(p, 'w', encoding='utf-8', newline='').write(new)
    print(f'A) label-width: {changed} arquivos, {total} ocorrencias')

# ----------------------------------------------------- B/C) colunas de tabela
TAG_OPEN = re.compile(r'<el-table-column\b')
PX_PER_CHAR = 7.2
PAD = 24
TETO = 175

def find_tag_end(t, start):
    i, q = start, None
    while i < len(t):
        c = t[i]
        if q:
            if c == q:
                q = None
        elif c in (chr(34), chr(39)):
            q = c
        elif c == '>':
            return i + 1
        i += 1
    return len(t)

def columns():
    files = widened = tooltips = 0
    for dp, dn, fs in os.walk(FE):
        for fn in fs:
            if not fn.endswith('.vue'):
                continue
            p = os.path.join(dp, fn)
            t = open(p, encoding='utf-8', newline='').read()
            if '<el-table-column' not in t:
                continue
            out, pos, changed = [], 0, False
            for m in TAG_OPEN.finditer(t):
                if m.start() < pos:
                    continue
                s = m.start()
                e = find_tag_end(t, s)
                tag = new = t[s:e]
                lm = re.search(r'label="([^"]*)"', new)
                wm = re.search(r'(?<!min-)\bwidth="(\d+)"', new)
                if lm and wm:
                    label, w = lm.group(1), int(wm.group(1))
                    if w >= 80:
                        needed = int(len(label) * PX_PER_CHAR + PAD)
                        final = max(w, min(needed, TETO))   # nunca encolhe
                        if final != w:
                            new = new[:wm.start()] + 'width="%d"' % final + new[wm.end():]
                            widened += 1
                if ('prop=' in new and 'show-overflow-tooltip' not in new
                        and 'type=' not in new and new.rstrip().endswith('/>')):
                    new = re.sub(r'\s*/>$', ' show-overflow-tooltip />', new.rstrip())
                    tooltips += 1
                if new != tag:
                    changed = True
                out.append(t[pos:s]); out.append(new); pos = e
            if changed:
                out.append(t[pos:])
                files += 1
                if not dry:
                    open(p, 'w', encoding='utf-8', newline='').write(''.join(out))
    print(f'B/C) colunas: {files} arquivos, {widened} larguras ampliadas, {tooltips} tooltips')

if __name__ == '__main__':
    label_widths()
    columns()
