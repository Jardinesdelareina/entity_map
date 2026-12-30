#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Служебная утилита: поиск потенциальных кросс-системных связей по колонкам.

Показывает:
  * колонки с COMMENT (pulse и др.) — переводчики смыслов;
  * «ключевые» бизнес-колонки (code/num/id/name), встречающиеся в >1 системе —
    кандидаты в логические связи для LOGICAL_LINKS в map_config.py.

Запуск: python entity-map/analyze_links.py
"""
import sys
from collections import defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from map_config import IGNORE_TABLES  # noqa: E402
from build_map import parse_dump, discover_systems, find_dumps_dir  # noqa: E402

KEY_HINTS = ('code', 'num', 'number', 'id', 'guid', 'coil', 'order', 'shift',
             'roll', 'slab', 'sheet', 'unit', 'aggregate', 'aggr', 'oper',
             'cert', 'quality', 'mark', 'nomen', 'customer', 'contragent',
             'doc', 'date', 'time', 'batch', 'part', 'grade', 'size', 'thick')

KEY_SKIP = ('id', 'createdby', 'updatedby', 'createdat', 'updatedat',
            'parentid', 'name', 'description', 'status', 'type', 'value',
            'position', 'sortorder', 'version', 'rowversion', 'rowversion')


def main():
    dumps = find_dumps_dir()
    systems = discover_systems(dumps)
    by_col = defaultdict(list)   # (col_lower) -> [(system, table, type, comment)]
    comments = []

    for sid, cfg in systems.items():
        tables = parse_dump(dumps / cfg['dump'])
        for t, d in tables.items():
            if t in IGNORE_TABLES:
                continue
            for c in d['columns']:
                cl = c['name'].lower()
                by_col[cl].append((sid, t, c['type'], d['comments'].get(c['name'])))
                if c['name'] in d['comments']:
                    comments.append((sid, t, c['name'], d['comments'][c['name']]))

    print('=' * 100)
    print('КОММЕНТАРИИ К КОЛОНКАМ (уникальные по смыслу)')
    print('=' * 100)
    seen = set()
    for sid, t, c, cm in sorted(comments):
        key = cm.lower()
        if key in seen:
            continue
        seen.add(key)
        print(f'[{sid:8s}] {t}.{c}: {cm}')

    print()
    print('=' * 100)
    print('КАНДИДАТЫ В КРОСС-СИСТЕМНЫЕ СВЯЗИ (колонка в >=2 системах)')
    print('=' * 100)
    for cl, refs in sorted(by_col.items()):
        systems = {r[0] for r in refs}
        if len(systems) < 2 or len(cl) <= 6:
            continue
        if not any(h in cl for h in KEY_HINTS):
            continue
        if cl in KEY_SKIP:
            continue
        # интересуют колонки, у которых хотя бы один non-PK
        interesting = [r for r in refs]
        types = {r[2].split('(')[0] for r in interesting}
        print(f'\n### {cl}  (типы: {sorted(types)})')
        per_sys = defaultdict(list)
        for sid, t, ty, cm in interesting:
            per_sys[sid].append((t, ty, cm))
        for sid in sorted(per_sys):
            items = per_sys[sid]
            print(f'  {sid:9s} x{len(items):3d}: ' +
                  ', '.join(f'{t}' for t, _, _ in items[:12]) +
                  (' ...' if len(items) > 12 else ''))
            for t, ty, cm in items[:3]:
                if cm:
                    print(f'      {t}: {cm}')


if __name__ == '__main__':
    main()
