#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Prepara o libjnidispatch.so do modulo Hikvision para rodar em kernel moderno.

PROBLEMA: ruoyi-haikang traz um jna.jar vendorizado com JNA **3.0.9** (2008). O
libjnidispatch.so dessa versao declara PT_GNU_STACK com o bit executavel ligado, e o
loader de kernels atuais recusa:

  java.lang.UnsatisfiedLinkError: /tmp/jna...tmp: cannot enable executable stack
  as shared object requires: Invalid argument

(o modulo Dahua traz JNA 5.4.0 e nao tem o problema)

SOLUCAO: extrair o .so da versao exata que o modulo usa e limpar o bit PF_X do
cabecalho PT_GNU_STACK — equivalente a `execstack -c`, mas sem depender do pacote
prelink. Manter a MESMA versao de JNA evita o erro de "version mismatch" que
apareceria ao trocar por um libjnidispatch novo.

Depois, o container aponta para o arquivo corrigido:
  -Djna.boot.library.path=/app/jna -Djna.nosys=false

Uso:  python infra/preparar-jna.py
"""
import os, struct, zipfile, sys

HERE = os.path.dirname(os.path.abspath(__file__))
WS = os.path.dirname(HERE)
JAR = os.path.join(WS, 'ruoyi-qs-nvr', 'ruoyi-modules', 'ruoyi-haikang',
                   'src', 'main', 'resources', 'jar', 'jna.jar')
OUT_DIR = os.path.join(HERE, 'jna')
PT_GNU_STACK = 0x6474E551
PF_X = 0x1


def extrair():
    z = zipfile.ZipFile(JAR)
    for cand in ('com/sun/jna/linux-amd64/libjnidispatch.so',
                 'com/sun/jna/linux-x86-64/libjnidispatch.so'):
        if cand in z.namelist():
            os.makedirs(OUT_DIR, exist_ok=True)
            dst = os.path.join(OUT_DIR, 'libjnidispatch.so')
            with open(dst, 'wb') as f:
                f.write(z.read(cand))
            print(f'extraido {cand} -> {dst} ({os.path.getsize(dst)} bytes)')
            return dst
    sys.exit('ERRO: libjnidispatch.so para linux x86-64 nao encontrado em ' + JAR)


def limpar_execstack(path):
    """Zera o bit PF_X do segmento PT_GNU_STACK (ELF64 little-endian)."""
    with open(path, 'r+b') as f:
        data = bytearray(f.read())
        if data[:4] != b'\x7fELF':
            sys.exit('ERRO: nao e um ELF')
        if data[4] != 2:
            sys.exit('ERRO: esperava ELF64')
        e_phoff = struct.unpack_from('<Q', data, 0x20)[0]
        e_phentsize = struct.unpack_from('<H', data, 0x36)[0]
        e_phnum = struct.unpack_from('<H', data, 0x38)[0]
        mudou = 0
        for i in range(e_phnum):
            off = e_phoff + i * e_phentsize
            p_type = struct.unpack_from('<I', data, off)[0]
            if p_type != PT_GNU_STACK:
                continue
            p_flags = struct.unpack_from('<I', data, off + 4)[0]
            if p_flags & PF_X:
                struct.pack_into('<I', data, off + 4, p_flags & ~PF_X)
                mudou += 1
                print(f'   PT_GNU_STACK: flags {p_flags:#x} -> {p_flags & ~PF_X:#x} (PF_X removido)')
            else:
                print('   PT_GNU_STACK ja estava sem PF_X')
        if mudou:
            f.seek(0)
            f.write(data)
        return mudou


if __name__ == '__main__':
    dst = extrair()
    n = limpar_execstack(dst)
    print('\n[ok]' if True else '')
    print(f'segmentos corrigidos: {n}')
    print('monte {} em /app/jna e passe -Djna.boot.library.path=/app/jna'.format(OUT_DIR))
