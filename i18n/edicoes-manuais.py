#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Edicoes manuais do frontend que o dicionario nao cobre (rodar depois de aplicar-traducao.py).

  1. main.ts        — locale pt-BR do moment (D-003) e remocao do import duplicado (B-007)
  2. index.scss     — stack de fontes latina (D-020) e import do pt-br.scss
  3. .env.*         — VITE_APP_TITLE e comentarios (D-002)

Idempotente: rodar duas vezes nao duplica nada.
"""
import os, sys

FE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'ruoyi-qs-nvr-ui')

def edit(rel, fn):
    p = os.path.join(FE, rel)
    t = open(p, encoding='utf-8', newline='').read()
    new = fn(t)
    if new != t:
        open(p, 'w', encoding='utf-8', newline='').write(new)
        print(f'   {rel}: atualizado')
    else:
        print(f'   {rel}: sem mudanca (idempotente)')

def main_ts(t):
    anchor = "import locale from 'element-plus/es/locale/lang/pt-br'"
    if anchor not in t:
        sys.exit('ERRO: locale pt-br nao aplicado em main.ts — rode aplicar-traducao.py antes')
    if "moment.locale('pt-br')" not in t:
        t = t.replace(anchor, anchor + "\n\n"
            "// Locale pt-BR do moment — independente do dayjs interno do Element Plus (D-003)\n"
            "import moment from 'moment'\n"
            "import 'moment/dist/locale/pt-br'\n"
            "moment.locale('pt-br')", 1)
    dup = "import '@/assets/styles/index.scss' // global css\n\nimport '@/assets/styles/index.scss' // global css\n"
    t = t.replace(dup, "import '@/assets/styles/index.scss' // global css\n")
    return t

def index_scss(t):
    old = ("  font-family: Helvetica Neue, Helvetica, PingFang SC, Hiragino Sans GB, "
           "Microsoft YaHei, Arial, sans-serif;")
    new = ("  // Stack para alfabeto latino. O original priorizava fontes CJK\n"
           "  // (PingFang SC, Hiragino Sans GB, Microsoft YaHei) — ver DECISION-LOG D-020.\n"
           "  font-family: -apple-system, BlinkMacSystemFont, \"Segoe UI\", Roboto, "
           "\"Helvetica Neue\",\n    Helvetica, Arial, \"Noto Sans\", sans-serif;")
    if old in t:
        t = t.replace(old, new)
    if "@use './pt-br.scss';" not in t:
        t = t.replace("@use './ruoyi.scss';", "@use './ruoyi.scss';\n@use './pt-br.scss';", 1)
    return t

def variables_scss(t):
    """D-028 — largura da sidebar 200px -> 248px.
    Medido no navegador: o rotulo "Programacao de gravacao" pede 161px so de texto e o
    slot disponivel em 200px de sidebar era 116px, cortando o item."""
    t = t.replace('$base-sidebar-width: 200px;',
                  '$base-sidebar-width: 248px;  // era 200px — rotulos pt-BR nao cabiam (D-028)')
    t = t.replace('$sideBarWidth: 200px;', '$sideBarWidth: 248px;')
    return t


ENVS = {
    '.env.development': ("# Título da página\nVITE_APP_TITLE = QS NVR\n\n"
                         "# Ambiente de desenvolvimento\nVITE_APP_ENV = 'development'\n\n"
                         "# QS NVR / ambiente de desenvolvimento\nVITE_APP_BASE_API = '/dev-api'\n"),
    '.env.production': ("# Título da página\nVITE_APP_TITLE = QS NVR\n\n"
                        "# Ambiente de produção\nVITE_APP_ENV = 'production'\n\n"
                        "# QS NVR / ambiente de produção\nVITE_APP_BASE_API = '/prod-api'\n\n"
                        "# Compressão no build: suporta gzip e brotli\nVITE_BUILD_COMPRESS = gzip\n"),
    '.env.staging': ("# Título da página\nVITE_APP_TITLE = QS NVR\n\n"
                     "# Ambiente de homologação\nVITE_APP_ENV = 'staging'\n\n"
                     "# QS NVR / ambiente de homologação\nVITE_APP_BASE_API = '/stage-api'\n\n"
                     "# Compressão no build: suporta gzip e brotli\nVITE_BUILD_COMPRESS = gzip\n"),
}

if __name__ == '__main__':
    print('edicoes manuais:')
    edit('src/main.ts', main_ts)
    edit('src/assets/styles/index.scss', index_scss)
    edit('src/assets/styles/variables.module.scss', variables_scss)
    for rel, content in ENVS.items():
        p = os.path.join(FE, rel)
        cur = open(p, encoding='utf-8', newline='').read() if os.path.exists(p) else ''
        if cur != content:
            open(p, 'w', encoding='utf-8', newline='').write(content)
            print(f'   {rel}: reescrito')
        else:
            print(f'   {rel}: sem mudanca')
