#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Мини-чекер баланса скобок в <script> HTML/JS.

Разбирает: строки ' " , шаблонные литералы `...${...}...` (с вложением),
комментарии // и /* */, regex-литералы (эвристика по предыдущему символу).
Цель — детектировать РЕАЛЬНЫЕ несопоставленные скобки без ложных срабатываний.

Запуск: python entity-map/js_check.py <file.html|file.js>
"""
import io
import sys

path = sys.argv[1]
h = io.open(path, encoding='utf-8').read()
js = h.split('<script>')[-1].split('</script>')[0] if '<script>' in h else h

OPEN, CLOSE = '([{', ')]}'


def regex_possible(p):
    return p == '' or p in '(,=:[!&|?{};+-*%~^<>'


i, n = 0, len(js)
line = 1
prev = ''
# brackets: стек ("( [ {", line); для ${ используется маркер '${'
brackets = []
ctx = ['code']        # 'code' | 'tpl' | 'str'
str_q = None
errs = []

while i < n:
    top = ctx[-1]
    c = js[i]
    nxt = js[i + 1] if i + 1 < n else ''

    if top == 'tpl':
        if c == '\\':
            i += 2
            continue
        if c == '\n':
            line += 1
            i += 1
            continue
        if c == '$' and nxt == '{':
            ctx.append('code')
            brackets.append(('${', line))
            i += 2
            prev = ''
            continue
        if c == '`':
            ctx.pop()
            i += 1
            prev = 's'
            continue
        i += 1
        continue

    if top == 'str':
        if c == '\\':
            i += 2
            continue
        if c == str_q:
            ctx.pop()
            i += 1
            prev = 's'
            continue
        if c == '\n':          # незакрытая строка — считаем концом
            ctx.pop()
            line += 1
            i += 1
            continue
        i += 1
        continue

    # ---- code context ----
    if c == '\n':
        line += 1
        i += 1
        continue
    if c == '/' and nxt == '/':
        i += 2
        while i < n and js[i] != '\n':
            i += 1
        prev = ''
        continue
    if c == '/' and nxt == '*':
        i += 2
        while i < n - 1 and not (js[i] == '*' and js[i + 1] == '/'):
            if js[i] == '\n':
                line += 1
            i += 1
        i += 2
        prev = '/'
        continue
    if c == '/' and regex_possible(prev):
        j, cls, ok = i + 1, False, False
        while j < n:
            ch = js[j]
            if ch == '\\':
                j += 2
                continue
            if ch == '\n':
                break
            if ch == '[':
                cls = True
            elif ch == ']':
                cls = False
            elif ch == '/' and not cls:
                ok = True
                break
            j += 1
        if ok:
            i = j + 1
            while i < n and js[i].isalpha():
                i += 1
            prev = '/'
            continue
        # не regex — делим как обычный символ
    if c in ('"', "'"):
        str_q = c
        ctx.append('str')
        i += 1
        continue
    if c == '`':
        ctx.append('tpl')
        i += 1
        prev = ''
        continue
    if c in ' \t\r':
        i += 1
        continue

    if c in OPEN:
        brackets.append((c, line))
    elif c in CLOSE:
        if c == '}' and brackets and brackets[-1][0] == '${':
            brackets.pop()
            ctx.pop()            # выход из ${...} в шаблон
        elif not brackets:
            errs.append(f'line {line}: лишняя "{c}"')
        else:
            o, l0 = brackets.pop()
            if o == '${':
                errs.append(f'line {line}: закрывает подстановку, открытую на {l0}')
            elif OPEN.index(o) != CLOSE.index(c):
                errs.append(f'line {line}: закрывает "{c}", а открыта "{o}" на {l0}')
    prev = c
    i += 1

for o, l0 in brackets:
    errs.append(f'line {l0}: не закрыта "{o}"')
print('\n'.join(errs) if errs else f'OK: баланс скобок в норме ({path})')
sys.exit(1 if errs else 0)
