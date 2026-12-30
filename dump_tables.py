#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Показывает все колонки указанных таблиц: dump_tables.py system Table1 Table2 ..."""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from build_map import parse_dump, discover_systems, find_dumps_dir  # noqa: E402

if len(sys.argv) < 2:
    print('usage: dump_tables.py <system> [Table ...]')
    sys.exit(1)
sid = sys.argv[1]
want = set(sys.argv[2:])
dumps = find_dumps_dir()
systems = discover_systems(dumps)
if sid not in systems:
    print(f'неизвестная подсистема "{sid}"; доступны: {", ".join(systems)}')
    sys.exit(1)
tables = parse_dump(dumps / systems[sid]['dump'])
for t in sorted(tables):
    if want and t not in want:
        continue
    d = tables[t]
    print(f'\n### {t}  (pk={d["pk"]}, fk={[ (f["columns"], f["ref_table"]) for f in d["fk"] ]})')
    for c in d['columns']:
        cm = d['comments'].get(c['name'], '')
        print(f'  {c["name"]:34s} {c["type"][:44]:44s} {cm}')
