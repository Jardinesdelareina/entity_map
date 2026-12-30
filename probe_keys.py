#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Точечный просмотр колонок по маскам — для разметки кросс-связей."""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from build_map import parse_dump, discover_systems, find_dumps_dir  # noqa: E402

MASKS = [r'coil', r'roll', r'slab', r'unit', r'cert', r'order', r'shift',
         r'section', r'equip', r'aggr', r'material', r'nomen', r'oper',
         r'store', r'storage', r'location', r'batch', r'part', r'state',
         r'status', r'ship', r'custom', r'client', r'contragent', r'doc',
         r'queue', r'plan', r'sched', r'quality', r'defect', r'type']

masks = sys.argv[1:] or MASKS

dumps = find_dumps_dir()
systems = discover_systems(dumps)
rows = []
for sid, cfg in systems.items():
    tables = parse_dump(dumps / cfg['dump'])
    for t, d in sorted(tables.items()):
        for c in d['columns']:
            cl = c['name'].lower()
            if any(re.search(m, cl) for m in masks):
                rows.append((sid, t, c['name'], c['type'],
                             d['comments'].get(c['name'], '')))

for sid in systems:
    print('=' * 100)
    print(f'### {sid}')
    print('=' * 100)
    for r in rows:
        if r[0] != sid:
            continue
        ty = r[3].replace('character varying', 'varchar') \
                 .replace('timestamp with time zone', 'timestamptz') \
                 .replace('double precision', 'float8')
        print(f'{r[1]:34s}.{r[2]:30s} {ty:28s} {r[4]}')
