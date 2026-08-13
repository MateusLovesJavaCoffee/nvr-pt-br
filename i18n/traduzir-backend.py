#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Traduz APENAS as mensagens do backend que chegam a UI (grupos B1-B4 do
INVENTARIO-STRINGS.md). Nao toca comentarios, log.* nem binding de SDK.

Alvos (a linha precisa casar o padrao E conter CJK dentro de "..."):
  B1  throw new *Exception("...")            -> vira `msg` do AjaxResult
  B2  AjaxResult.error(...) / R.fail(...)    -> vira toast
  B3  @Excel(name=..., readConverterExp=...) -> cabecalho da planilha exportada
  B4  @NotNull/@NotBlank/@Size/... message=  -> erro de validacao 400

Uso:
  python traduzir-backend.py --dry-run
  python traduzir-backend.py
"""
import os, re, sys, json, argparse, collections

BASE = os.path.dirname(os.path.abspath(__file__))
BE = os.path.join(os.path.dirname(BASE), 'ruoyi-qs-nvr')

sys.path.insert(0, BASE)
from importlib import import_module
apl = import_module('aplicar-traducao'.replace('-', '_')) if False else None

CJK = re.compile(r'[一-鿿]')
RUN = re.compile(r'[一-鿿　-〿＀-￯]+')
STR = re.compile(r'"((?:[^"\\]|\\.)*)"')

PATTERNS = [
    ('B1', re.compile(r'throw\s+new\s+\w*(?:Exception|Error)\s*\(')),
    ('B2', re.compile(r'\b(?:AjaxResult|R)\s*\.\s*(?:error|fail|success|ok|warn)\s*\(')),
    ('B3', re.compile(r'@Excel\s*\(')),
    ('B4', re.compile(r'@(?:NotNull|NotBlank|NotEmpty|Size|Pattern|Email|Min|Max|Length)\s*\(')),
    # B5: @Log(title=...) alimenta sys_oper_log.title, exibido na coluna 'Módulo' da
    # tela Log de operações — é texto de UI, gravado em runtime.
    ('B5', re.compile(r'@Log\s*\(')),
    # B6: mensagens que viram corpo de resposta HTTP sem passar por AjaxResult/R/exception.
    # Descobertas em runtime: o gateway devolvia "servico nao encontrado" em chines e o
    # BaseController marcava TODA listagem paginada com msg="consulta ok" em chines.
    ('B6', re.compile(r'\b(?:msg|message|errorMsg|errMsg)\s*=\s*"')),
    ('B6', re.compile(r'\.set(?:Msg|Message)\s*\(')),
    ('B6', re.compile(r'(?:renderString|webFluxResponseWriter)\s*\(')),
    ('B6', re.compile(r'@Xss\s*\(')),
    # B7: rotulo de enum de dominio — serializado na resposta e exibido em select/tabela
    ('B7', re.compile(r'^\s*[A-Z][A-Z0-9_]*\s*\(\s*"')),
    # B8: rotulo gerado em runtime pelos modulos de SDK e devolvido no JSON da resposta
    # (ex. statusDesc="normal", cameraType="local"). Restrito por SDK_LAYERS abaixo,
    # para nao tocar os bindings JNA de struct.
    ('B8', re.compile(r'\breturn \s*"')),
    ('B8', re.compile(r'\.set\w+\s*\(\s*"')),
    ('B8', re.compile(r'\.put\s*\(\s*"[^"]*"\s*,')),
    ('B8', re.compile(r'\?\s*"[^"]*"\s*:\s*"')),
    # atribuicao direta a variavel de rotulo (statusDesc = "...") — seguro porque B8
    # so vale nas camadas de servico/controller/callback dos modulos de SDK
    ('B8', re.compile(r'\b\w+\s*=\s*"')),
]

# B8 so vale nestas camadas dos modulos de SDK; fora daqui a linha nao e considerada.
SDK_LAYERS = ('ruoyi-modules/ruoyi-haikang/', 'ruoyi-modules/ruoyi-dahua/',
              'ruoyi-modules/ruoyi-onvif/', 'ruoyi-modules/ruoyi-haikang-isup/',
              # B-021: o modulo zlm tambem monta msg de resposta fora dos padroes B1-B7
              'ruoyi-modules/ruoyi-zlm/')
SDK_OK = ('/service/', '/controller/', '/callback/')
SDK_SKIP = ('HCNetSDK.java', 'NetSDKLib.java', 'HCISUPAlarm.java', 'HCISUPCMS.java',
            'HCISUPPreview.java', 'HCISUPPlayBack.java', 'ToolKits.java', 'HCNetSDKJNAInstance.java')

def b8_permitido(rel):
    if not rel.startswith(SDK_LAYERS):
        return False
    if any(s in rel for s in SDK_SKIP):
        return False
    return any(c in rel for c in SDK_OK)

def load_dic():
    dic, pre = {}, {}
    for fn in sorted(os.listdir(BASE)):
        if not (fn.startswith('dic-') and fn.endswith('.json')):
            continue
        if 'seed' in fn:              # seed do banco nao vale para Java
            continue
        data = json.load(open(os.path.join(BASE, fn), encoding='utf-8'))
        tgt = pre if 'prepasse' in fn else dic
        for k, v in data.items():
            if not k.startswith('_'):
                tgt[k] = v
    return dic, pre

def translate_run(run, dic):
    if run in dic:
        return dic[run], True
    maxlen = max(len(k) for k in dic)
    parts, i, ok = [], 0, True
    while i < len(run):
        for L in range(min(maxlen, len(run) - i), 0, -1):
            if run[i:i + L] in dic:
                parts.append(dic[run[i:i + L]]); i += L; break
        else:
            if CJK.search(run[i]):
                ok = False
            parts.append(run[i]); i += 1
    return re.sub(r'\s+', ' ', ' '.join(p for p in parts if p)).strip(), ok

def translate_literal(lit, dic, pre, leftovers):
    for k in sorted(pre, key=len, reverse=True):
        if k in lit and not k.startswith('lang=') and 'element-plus' not in k:
            lit = lit.replace(k, pre[k])
    def repl(m):
        run = m.group(0)
        if not CJK.search(run):
            return run
        out, ok = translate_run(run, dic)
        if not ok:
            leftovers[run] += 1
        s, e = m.span()
        before = lit[s - 1] if s > 0 else ''
        after = lit[e] if e < len(lit) else ''
        if out and before.isascii() and before.isalnum() and out[0].isalnum():
            out = ' ' + out
        if out and after.isascii() and after.isalnum() and out[-1].isalnum():
            out = out + ' '
        return out
    return RUN.sub(repl, lit)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--dry-run', action='store_true')
    a = ap.parse_args()
    dic, pre = load_dic()
    print(f'dicionario: {len(dic)} entradas')

    leftovers = collections.Counter()
    per_group = collections.Counter()
    changed_files, changed_lines = 0, 0
    touched = []

    for dp, dn, fs in os.walk(BE):
        dn[:] = [d for d in dn if d not in ('.git', 'target')]
        for fn in fs:
            if not fn.endswith('.java'):
                continue
            p = os.path.join(dp, fn)
            txt = open(p, encoding='utf-8', errors='replace', newline='').read()
            if not CJK.search(txt):
                continue
            lines = txt.split('\n')
            local = 0
            for i, ln in enumerate(lines):
                if not CJK.search(ln):
                    continue
                rel_atual = os.path.relpath(p, BE).replace(os.sep, '/')
                grp = next((g for g, rx in PATTERNS
                            if rx.search(ln) and (g != 'B8' or b8_permitido(rel_atual))), None)
                if not grp:
                    continue
                def sub(m):
                    inner = m.group(1)
                    if not CJK.search(inner):
                        return m.group(0)
                    return '"' + translate_literal(inner, dic, pre, leftovers) + '"'
                new = STR.sub(sub, ln)
                if new != ln:
                    lines[i] = new
                    local += 1
                    per_group[grp] += 1
            if local:
                changed_files += 1
                changed_lines += local
                touched.append(os.path.relpath(p, BE).replace('\\', '/'))
                if not a.dry_run:
                    open(p, 'w', encoding='utf-8', newline='').write('\n'.join(lines))

    print(f"\narquivos alterados: {changed_files}{' (dry-run)' if a.dry_run else ''}")
    print(f"linhas alteradas:   {changed_lines}")
    for g in ['B1', 'B2', 'B3', 'B4', 'B5', 'B6', 'B7', 'B8']:
        print(f'   {g}: {per_group[g]}')
    if leftovers:
        print(f'\nruns com CJK remanescente ({len(leftovers)}):')
        for r, n in leftovers.most_common(40):
            print(f'   {n:4}  {r}')
    with open(os.path.join(BASE, 'backend-alvos.txt'), 'w', encoding='utf-8') as f:
        f.write('# arquivos Java tocados pela traducao de mensagens de UI (grupos B1-B4)\n')
        f.write('\n'.join(sorted(touched)) + '\n')
    print(f'\n[ok] backend-alvos.txt com {len(touched)} arquivos')

if __name__ == '__main__':
    main()
