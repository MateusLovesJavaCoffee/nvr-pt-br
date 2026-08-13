#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Aplica a traducao PT-BR determinística nos repositorios ruoyi-qs-nvr / ruoyi-qs-nvr-ui.

Estrategia (ver DECISION-LOG.md D-014):
  1. PRE-PASSE  — substituicoes literais em texto cru (botoes com espacamento CJK,
                  ex. "确 定", e frases que atravessam pontuacao ASCII).
  2. RUN-PASSE  — substitui cada "run" CJK contiguo pela entrada do dicionario,
                  sempre tentando a chave MAIS LONGA primeiro.
  3. COMPOSICAO — para runs sem entrada exata, segmenta em sub-runs conhecidos
                  (greedy, mais longo primeiro) e junta com espaco. Usado
                  principalmente na cauda de comentarios.

Uso:
  python aplicar-traducao.py --alvo frontend           # aplica no src/ do frontend
  python aplicar-traducao.py --alvo frontend --dry-run # so relatorio
  python aplicar-traducao.py --residual frontend       # lista runs CJK restantes
"""
import os, re, sys, json, argparse, collections

BASE = os.path.dirname(os.path.abspath(__file__))
WS = os.path.dirname(BASE)
FE = os.path.join(WS, 'ruoyi-qs-nvr-ui')
BE = os.path.join(WS, 'ruoyi-qs-nvr')

CJK = re.compile(r'[一-鿿]')
RUN = re.compile(r'[一-鿿　-〿＀-￯]+')

TEXT_EXT = {'.vue', '.ts', '.js', '.scss', '.css', '.svg', '.html', '.json', '.java', '.sql'}

# ---------------------------------------------------------------- dicionario

def load_dic(alvo=None):
    """Carrega todos os dic-*.json em ordem alfabetica. Chaves '_'-prefixadas sao ignoradas.

    dic-10-seed-*.json contem traducoes especificas do seed do banco (rotulo de menu,
    label de dicionario) que CONFLITAM de proposito com o uso das mesmas palavras no
    frontend (ex. 正常 = 'Normal' na UI, 'Ativo' como label de sys_dict_data). Por isso
    esse lote so entra quando o alvo e 'sql'.
    """
    dic = {}
    pre = {}
    for fn in sorted(os.listdir(BASE)):
        if not (fn.startswith('dic-') and fn.endswith('.json')):
            continue
        if 'seed' in fn and alvo != 'sql':
            continue
        if 'backend' in fn:
            continue   # lote exclusivo de traduzir-backend.py
        with open(os.path.join(BASE, fn), encoding='utf-8') as f:
            data = json.load(f)
        target = pre if 'prepasse' in fn else dic
        for k, v in data.items():
            if k.startswith('_'):
                continue
            if k in target and target[k] != v:
                print(f"  [aviso] chave duplicada com valor diferente em {fn}: {k!r}"
                      f" ({target[k]!r} -> {v!r})")
            target[k] = v
    return dic, pre

# ---------------------------------------------------------------- traducao

def translate_run(run, dic, memo, stats):
    """Traduz um run CJK completo. Retorna (texto, modo)."""
    if run in memo:
        return memo[run]
    if run in dic:
        res = (dic[run], 'exato')
    else:
        # composicao greedy, chave mais longa primeiro
        parts, i, ok = [], 0, True
        maxlen = max((len(k) for k in dic), default=1)
        while i < len(run):
            for L in range(min(maxlen, len(run) - i), 0, -1):
                seg = run[i:i + L]
                if seg in dic:
                    parts.append(dic[seg])
                    i += L
                    break
            else:
                ch = run[i]
                if CJK.search(ch):
                    ok = False
                    parts.append(ch)
                else:
                    parts.append(ch)   # pontuacao CJK sem entrada
                i += 1
        txt = ' '.join(p for p in parts if p != '')
        txt = re.sub(r'\s+', ' ', txt).strip()
        res = (txt, 'composto' if ok else 'parcial')
    memo[run] = res
    stats[res[1]] += 1
    return res

def translate_text(txt, dic, pre, memo, stats):
    # 1. pre-passe (literais crus, ordem: mais longo primeiro)
    for k in sorted(pre, key=len, reverse=True):
        if k in txt:
            txt = txt.replace(k, pre[k])
    # 2. run-passe
    #    Insere espaco quando o run CJK encosta em alfanumerico ASCII: em chines
    #    "海康SDK" nao precisa de separador, em portugues "HikvisionSDK" precisa.
    def repl(m):
        run = m.group(0)
        if not CJK.search(run):
            return run
        out = translate_run(run, dic, memo, stats)[0]
        if not out:
            return out
        s, e = m.span()
        before = txt[s - 1] if s > 0 else ''
        after = txt[e] if e < len(txt) else ''
        if before.isalnum() and before.isascii() and out[0].isalnum():
            out = ' ' + out
        if after.isalnum() and after.isascii() and out[-1].isalnum():
            out = out + ' '
        return out
    return RUN.sub(repl, txt)

# ---------------------------------------------------------------- alvos

def files_frontend():
    out = []
    for dp, dn, fs in os.walk(os.path.join(FE, 'src')):
        dn[:] = [d for d in dn if d != 'node_modules']
        for f in fs:
            if os.path.splitext(f)[1].lower() in TEXT_EXT:
                out.append(os.path.join(dp, f))
    for extra in ['index.html', 'vite.config.ts', 'package.json',
                  '.env.development', '.env.production', '.env.staging']:
        p = os.path.join(FE, extra)
        if os.path.exists(p):
            out.append(p)
    for dp, dn, fs in os.walk(os.path.join(FE, 'vite')):
        for f in fs:
            out.append(os.path.join(dp, f))
    return out

def files_sql():
    return [os.path.join(BE, 'sql', 'ry-cloud.sql'),
            os.path.join(BE, 'sql', 'ry-config.sql')]

def files_backend_ui():
    """Somente arquivos Java cujos literais CJK chegam a UI (grupos B1-B4)."""
    with open(os.path.join(BASE, 'backend-alvos.txt'), encoding='utf-8') as f:
        rels = [l.strip() for l in f if l.strip() and not l.startswith('#')]
    return [os.path.join(BE, r.replace('/', os.sep)) for r in rels]

TARGETS = {'frontend': files_frontend, 'sql': files_sql, 'backend': files_backend_ui}

# ---------------------------------------------------------------- main

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--alvo', choices=list(TARGETS))
    ap.add_argument('--residual', choices=list(TARGETS))
    ap.add_argument('--dry-run', action='store_true')
    ap.add_argument('--top', type=int, default=60)
    a = ap.parse_args()

    dic, pre = load_dic(a.alvo or a.residual)
    print(f"dicionario: {len(dic)} entradas de run + {len(pre)} de pre-passe")

    if a.residual:
        files = TARGETS[a.residual]()
        rest = collections.Counter()
        per_file = collections.Counter()
        for p in files:
            if not os.path.exists(p):
                continue
            t = open(p, encoding='utf-8', errors='replace').read()
            rs = [r for r in RUN.findall(t) if CJK.search(r)]
            if rs:
                per_file[os.path.relpath(p, WS).replace('\\', '/')] = len(rs)
                rest.update(rs)
        print(f"\nRESIDUAL: {len(rest)} runs unicos, {sum(rest.values())} ocorrencias, "
              f"{len(per_file)} arquivos")
        print("\n-- arquivos --")
        for f, n in per_file.most_common(25):
            print(f"  {n:6}  {f}")
        print(f"\n-- top {a.top} runs --")
        for s, n in rest.most_common(a.top):
            print(f"  {n:5}  {s}")
        with open(os.path.join(BASE, f'residual-{a.residual}.txt'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(f'{n}\t{s}' for s, n in rest.most_common()))
        return

    files = TARGETS[a.alvo]()
    memo, stats = {}, collections.Counter()
    changed = 0
    for p in files:
        if not os.path.exists(p):
            print(f"  [ausente] {p}")
            continue
        t = open(p, encoding='utf-8', errors='replace', newline='').read()
        if not CJK.search(t):
            continue
        new = translate_text(t, dic, pre, memo, stats)
        if new != t:
            changed += 1
            if not a.dry_run:
                open(p, 'w', encoding='utf-8', newline='').write(new)
    print(f"\narquivos alterados: {changed}{' (dry-run)' if a.dry_run else ''}")
    print(f"runs traduzidos — exato: {stats['exato']}  composto: {stats['composto']}  "
          f"parcial (CJK remanescente): {stats['parcial']}")
    if stats['parcial']:
        print("\nruns com CJK remanescente (adicionar ao dicionario):")
        for run, (txt, mode) in list(memo.items()):
            if mode == 'parcial':
                print(f"  {run}   ->   {txt}")

if __name__ == '__main__':
    main()
