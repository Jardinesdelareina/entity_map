#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Entity Map — карта связей сущностей по дампам pg_dump.

Подсистемы обнаруживаются автоматически: каждый *.sql в каталоге дампов —
отдельная подсистема (имя = имя файла без _dump). Проектно-независимо:
добавили/убрали дампы — карта перестроилась. map_config.py содержит только
необязательные переопределения (названия, цвета, домены, кросс-связи).

Читает pg_dump (--schema-only) файлы из каталога dump/ и пересобирает артефакты:
  out/entity_map.json      - полная модель (таблицы, колонки, ключи, связи)
  out/entity_map.html      - интерактивная карта (browser, vis-network)
  out/CHEATSHEET.md        - markdown-шпаргалка системного аналитика
  out/mermaid_all.md       - Mermaid ER-диаграммы по кластерам (+ общий обзор)
  out/entity_map.dot       - Graphviz DOT
  out/diff_report.md       - что изменилось с прошлой сборки

Запуск:  python entity-map/build_map.py [--dumps dump] [--out entity-map/out]

Обновить дампы:  bash dump/dump_databases.sh   (затем повторно запустить этот скрипт)
"""

import argparse
import datetime
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

from map_config import (  # noqa: E402
    SYSTEMS, TABLE_GROUPS, ENTITY_RU, COLUMN_RU, LOGICAL_LINKS,
    IGNORE_TABLES, IGNORE_DUMPS, SYSTEM_COLORS,
)

# Палитра для автораскраски подсистем, которых нет в map_config.SYSTEM_COLORS.
SYSTEM_PALETTE = ['#e67e22', '#2980b9', '#27ae60', '#8e44ad', '#c0392b',
                  '#16a085', '#d35400', '#2c3e50', '#9b59b6', '#1abc9c',
                  '#f39c12', '#3498db', '#e74c3c', '#2ecc71', '#7f8c8d',
                  '#5d6d7e']


def find_dumps_dir(cli: str = None) -> Path:
    """Каталог дампов: явный из CLI / переменной среды ENTITY_MAP_DUMPS,
    иначе entity-map/dump, иначе ../dump."""
    if cli:
        return Path(cli)
    import os
    env = (os.environ.get('ENTITY_MAP_DUMPS') or '').strip()
    if env:
        return Path(env)
    for d in (HERE / 'dump', HERE.parent / 'dump'):
        if d.is_dir():
            return d
    return HERE.parent / 'dump'


def discover_systems(dumps_dir: Path) -> dict:
    """Автообнаружение подсистем: каждый *.sql в каталоге дампов — подсистема
    (id = имя файла без суффикса _dump). map_config.SYSTEMS/SYSTEM_COLORS —
    только необязательные переопределения (человеческое название, цвет);
    всё остальное генерируется автоматически. Программа не зависит от
    конкретного проекта: положили новые дампы — появились новые подсистемы."""
    found = {}
    for f in sorted(dumps_dir.glob('*.sql')):
        sid = f.stem[:-5] if f.stem.endswith('_dump') else f.stem
        if sid in IGNORE_DUMPS:
            continue
        found[sid] = f
    systems = {}
    # авто-цвета не должны совпадать с закреплёнными в SYSTEM_COLORS
    auto_i = sum(1 for sid in found if sid in SYSTEM_COLORS)
    for sid, f in found.items():
        cfg = dict(SYSTEMS.get(sid, {}))
        cfg['dump'] = f.name
        cfg.setdefault('title', sid)
        if sid in SYSTEM_COLORS:
            cfg['color'] = SYSTEM_COLORS[sid]
        else:
            # цвета из палитры получает только автоопределённое; нумерация
            # сквозная, чтобы цвета новых подсистем не совпадали с закреплёнными
            cfg.setdefault('color', SYSTEM_PALETTE[auto_i % len(SYSTEM_PALETTE)])
            auto_i += 1
        systems[sid] = cfg
    return systems

# ----------------------------------------------------------------------------
# Парсер pg_dump schema-only
# ----------------------------------------------------------------------------

RE_CREATE_TABLE = re.compile(
    r'^CREATE TABLE (?:public\.)?"?([A-Za-z0-9_]+)"? \(\n(.*?)\n\);',
    re.MULTILINE | re.DOTALL)
RE_TABLE_CONSTRAINT = re.compile(r'^\s{4}(?:CONSTRAINT|PRIMARY KEY|FOREIGN KEY|UNIQUE|EXCLUDE)\b')
RE_COLUMN = re.compile(r'^\s{4}"?([A-Za-z0-9_]+)"?\s+(.+?),?\s*$')
RE_ALTER_BLOCK = re.compile(
    r'^ALTER TABLE (?:ONLY )?public\."?([A-Za-z0-9_]+)"?\s+(ADD CONSTRAINT .*?);',
    re.MULTILINE | re.DOTALL)
RE_COMMENT_COLUMN = re.compile(
    r"^COMMENT ON COLUMN public\.\"?([A-Za-z0-9_]+)\"?\.\"?([A-Za-z0-9_]+)\"? "
    r"IS '((?:[^']|'')*)';$", re.MULTILINE)
RE_COMMENT_TABLE = re.compile(
    r"^COMMENT ON TABLE public\.\"?([A-Za-z0-9_]+)\"? IS '((?:[^']|'')*)';$",
    re.MULTILINE)
RE_ALTER_OWNER = re.compile(r'^ALTER TABLE public\.')
RE_IDENTITY = re.compile(r'^ALTER TABLE (?:ONLY )?public\.\"?([A-Za-z0-9_]+)\"? ALTER COLUMN \"?([A-Za-z0-9_]+)\"? ADD GENERATED')


def unquote_ident(s: str) -> str:
    s = s.strip()
    if s.startswith('"') and s.endswith('"'):
        return s[1:-1]
    return s


def split_ident_list(s: str) -> list:
    """Разбирает список идентификаторов вида "a", b, "c d"."""
    out, cur, in_q = [], '', False
    for ch in s:
        if ch == '"':
            in_q = not in_q
            cur += ch
        elif ch == ',' and not in_q:
            out.append(cur.strip())
            cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return [unquote_ident(x) for x in out]


def parse_dump(path: Path) -> dict:
    """Возвращает {table: {columns:[...], pk:[], pk_name, unique:[...],
    fk:[...], comments:{col:comment}, table_comment}}."""
    text = path.read_text(encoding='utf-8', errors='replace')

    tables: dict = {}

    # 1. блоки CREATE TABLE
    for m in RE_CREATE_TABLE.finditer(text):
        tname, body = m.group(1), m.group(2)
        if tname in IGNORE_TABLES:
            continue
        t = {'columns': [], 'pk': [], 'pk_name': None,
             'unique': [], 'fk': [], 'comments': {}, 'table_comment': None}
        for ln in body.split('\n'):
            if RE_TABLE_CONSTRAINT.match(ln):
                continue
            cm = RE_COLUMN.match(ln)
            if not cm:
                continue
            name, rest = cm.group(1), cm.group(2).rstrip(',')
            col = {'name': name, 'type': rest.strip(),
                   'nullable': 'NOT NULL' not in rest,
                   'identity': False, 'default': None}
            dm = re.search(r"DEFAULT (.+?)(?: NOT NULL)?$", rest)
            if dm:
                col['default'] = dm.group(1).strip()
            t['columns'].append(col)
        tables[tname] = t

    # 2. PK / FK / UNIQUE из ALTER TABLE ... ADD CONSTRAINT
    for m in RE_ALTER_BLOCK.finditer(text):
        tname, rec = m.group(1), m.group(2)
        if tname not in tables:
            continue
        rec1 = ' '.join(rec.split())
        mc = re.search(r'ADD CONSTRAINT "?([A-Za-z0-9_~]+)"? ', rec1)
        cname = mc.group(1) if mc else None

        if 'PRIMARY KEY' in rec1:
            cols = split_ident_list(re.search(r'PRIMARY KEY \((.*?)\)', rec1).group(1))
            tables[tname]['pk'] = cols
            tables[tname]['pk_name'] = cname
        elif 'FOREIGN KEY' in rec1:
            cols = split_ident_list(re.search(r'FOREIGN KEY \((.*?)\)', rec1).group(1))
            rm = re.search(r'REFERENCES (?:[\w$]+\.)?"?([A-Za-z0-9_]+)"?\s*\((.*?)\)', rec1)
            if not rm:      # нераспознанный синтаксис — пропускаем запись, не падаем
                print(f'  [warn] не разобран FK {cname} таблицы {tname}')
                continue
            tgt, tcols = rm.group(1), split_ident_list(rm.group(2))
            od = re.search(r'ON DELETE (\w+(?: \w+)?)', rec1)
            tables[tname]['fk'].append({'name': cname, 'columns': cols,
                                        'ref_table': tgt, 'ref_columns': tcols,
                                        'on_delete': od.group(1) if od else 'NO ACTION'})
        elif 'UNIQUE' in rec1:
            cols = split_ident_list(re.search(r'UNIQUE \((.*?)\)', rec1).group(1))
            tables[tname]['unique'].append({'name': cname, 'columns': cols})

    # 3. комментарии
    for m in RE_COMMENT_COLUMN.finditer(text):
        t, c, cm = m.group(1), m.group(2), m.group(3)
        if t in tables and cm.strip():
            tables[t]['comments'][c] = cm.replace("''", "'").strip()

    for m in RE_COMMENT_TABLE.finditer(text):
        t, cm = m.group(1), m.group(2)
        if t in tables and cm.strip():
            tables[t]['table_comment'] = cm.replace("''", "'").strip()

    # identity
    for m in RE_IDENTITY.finditer(text):
        t, c = m.group(1), m.group(2)
        if t in tables:
            for col in tables[t]['columns']:
                if col['name'] == c:
                    col['identity'] = True

    return tables


# ----------------------------------------------------------------------------
# Построение графа
# ----------------------------------------------------------------------------

def norm_type(t: str) -> str:
    t = re.split(r'\s+DEFAULT\s+|\s+NOT NULL\b', t)[0].strip().lower()
    if t.startswith('character varying'):
        return 'varchar' + (t[t.find('('):] if '(' in t else '')
    if t.startswith('numeric'):
        return 'numeric' + (t[t.find('('):] if '(' in t else '')
    if 'timestamp' in t:
        return 'timestamptz' if 'time zone' in t else 'timestamp'
    return t


def ru_name(table: str) -> str:
    return ENTITY_RU.get(table, '')


def build_graph(all_tables: dict, system_of: dict) -> dict:
    """all_tables: {system: {table: parsed}}; system_of: {table: [systems]}."""
    nodes = {}
    for system, tables in all_tables.items():
        for tname, t in tables.items():
            pk = set(t['pk'])
            fk_cols = {}
            for fk in t['fk']:
                for c in fk['columns']:
                    fk_cols[c] = fk
            cols = []
            for c in t['columns']:
                cols.append({
                    'name': c['name'],
                    'type': norm_type(c['type']),
                    'pk': c['name'] in pk,
                    'fk': c['name'] in fk_cols,
                    'unique': any(c['name'] in u['columns'] and len(u['columns']) == 1
                                  for u in t['unique']),
                    'nullable': c['nullable'],
                    'identity': c['identity'],
                    'default': c['default'],
                    'comment': t['comments'].get(c['name']),
                    'ru': COLUMN_RU.get(c['name']),
                    'ref': (f"{fk_cols[c['name']]['ref_table']}"
                            if c['name'] in fk_cols else None),
                })
            group = TABLE_GROUPS.get(system, {}).get(tname, 'Прочее')
            nodes[f"{system}.{tname}"] = {
                'id': f"{system}.{tname}",
                'system': system,
                'table': tname,
                # русское имя: из конфигурации, иначе из COMMENT ON TABLE,
                # иначе — имя таблицы как есть
                'ru': ru_name(tname) or t['table_comment'] or tname,
                'group': group,
                'columns': cols,
                'table_comment': t['table_comment'],
            }

    edges = []
    seen_pairs = set()
    for system, tables in all_tables.items():
        for tname, t in tables.items():
            for fk in t['fk']:
                # FK физически существует только внутри своей БД
                tgt_sys = system
                key = (system, tname, fk['ref_table'], tuple(fk['columns']))
                if key in seen_pairs:
                    continue
                seen_pairs.add(key)
                src_unique = len(fk['columns']) == 1 and any(
                    u['columns'] == fk['columns'] for u in t['unique'])
                edges.append({
                    'from': f"{system}.{tname}",
                    'to': f"{tgt_sys or system}.{fk['ref_table']}",
                    'from_col': fk['columns'],
                    'to_col': fk['ref_columns'],
                    'kind': 'fk',
                    'cross': tgt_sys is not None and tgt_sys != system,
                    'cardinality': '1:1' if src_unique else '1:N',
                    'on_delete': fk['on_delete'],
                    'name': fk['name'],
                })

    # логические (кросс-системные) связи из конфигурации
    used = set()

    def pick(table, want):
        """Система таблицы; при коллизии имён используется явное указание system."""
        cands = system_of.get(table, [])
        if not cands:
            return None
        if want:
            return want if want in cands else None
        return cands[0] if len(cands) == 1 else None

    for lk in LOGICAL_LINKS:
        # записи конфига, относящиеся к подсистемам, которых нет в текущем
        # наборе дампов (например, дамп другого проекта) — пропускаем молча
        if lk.get('system') and lk['system'] not in all_tables:
            continue
        src_sys = pick(lk['table'], lk.get('system'))
        dst_sys = pick(lk['target'], lk.get('target_system'))
        if not src_sys or not dst_sys:
            print(f"  [hint] пропущен (неоднозначно/нет таблицы): "
                  f"{lk.get('system', '?')}.{lk['table']} -> {lk['target']}")
            continue
        key = (src_sys, lk['table'], lk['target'], lk['column'])
        if key in used:
            continue
        used.add(key)
        edges.append({
            'from': f"{src_sys}.{lk['table']}",
            'to': f"{dst_sys}.{lk['target']}",
            'from_col': [lk['column']],
            'to_col': [lk.get('target_column', lk['column'])],
            'kind': 'logical',
            'cross': src_sys != dst_sys,
            'cardinality': lk.get('cardinality', '1:N'),
            'on_delete': None,
            'name': None,
            'note': lk.get('note', ''),
            'confidence': lk.get('confidence', 'manual'),
        })

    # метрики узлов: связаны ли с другими системами
    cross_deg = {}
    deg = {}
    for e in edges:
        deg[e['from']] = deg.get(e['from'], 0) + 1
        deg[e['to']] = deg.get(e['to'], 0) + 1
        if e['cross']:
            cross_deg[e['from']] = cross_deg.get(e['from'], 0) + 1
            cross_deg[e['to']] = cross_deg.get(e['to'], 0) + 1
    for nid, n in nodes.items():
        n['degree'] = deg.get(nid, 0)
        n['cross_degree'] = cross_deg.get(nid, 0)
        n['n_columns'] = len(n['columns'])

    return {'nodes': nodes, 'edges': edges}


def verify_hints(graph: dict) -> list:
    """Проверка, что колонки из логических подсказок реально существуют."""
    problems = []
    nodes = graph['nodes']
    for e in graph['edges']:
        if e['kind'] != 'logical':
            continue
        src, dst = nodes.get(e['from']), nodes.get(e['to'])
        if not src or not dst:
            problems.append(f"нет узла {e['from']} / {e['to']}")
            continue
        snames = {c['name'] for c in src['columns']}
        dnames = {c['name'] for c in dst['columns']}
        for c in e['from_col']:
            if c not in snames:
                problems.append(f"{e['from']}.{c}: колонка не найдена")
        for c in e['to_col']:
            if c not in dnames:
                problems.append(f"{e['to']}.{c}: колонка не найдена")
    return problems


# ----------------------------------------------------------------------------
# Выводы
# ----------------------------------------------------------------------------

def dump_json(graph: dict, meta: dict, path: Path, systems: dict):
    payload = {'meta': meta, 'systems': {
        k: {'title': v['title'], 'color': v['color']} for k, v in systems.items()},
        'nodes': graph['nodes'], 'edges': graph['edges']}
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding='utf-8')


def gen_mermaid(graph: dict, out_path: Path, systems: dict):
    """Mermaid erDiagram: обзор систем + диаграмма по каждому кластеру."""
    nodes, edges = graph['nodes'], graph['edges']

    def safe(x):
        return re.sub(r'[^0-9A-Za-z_]', '_', x)

    def mlabel(nid):
        return safe(nid.replace('.', '_'))

    lines = []
    lines.append('# Mermaid: карта связей сущностей (Entity Map)')
    lines.append('')
    lines.append('> Генерируется скриптом `entity-map/build_map.py`. Не редактировать вручную.')
    lines.append('')

    # --- обзор: системы + кросс-связи ---
    lines.append('## 0. Обзор: подсистемы и кросс-системные связи')
    lines.append('')
    lines.append('```mermaid')
    lines.append('flowchart LR')
    for sid, s in systems.items():
        title = s['title']
        lines.append(f'    {sid}["{title}<br/>({sid})"]:::sys_{sid}')
    lines.append('')
    seen = set()
    for e in edges:
        if not e['cross']:
            continue
        a, b = e['from'].split('.')[0], e['to'].split('.')[0]
        pair = (min(a, b), max(a, b))
        label = f"{e['from'][e['from'].find('.')+1:]}.{e['from_col'][0]}"
        if pair in seen:
            continue
        seen.add(pair)
        style = '-->' if e['kind'] == 'fk' else '-.->'
        lines.append(f'    {a} {style}|{label}| {b}')
    for sid, s in systems.items():
        lines.append(f'    classDef sys_{sid} fill:{s["color"]}22,stroke:{s["color"]},stroke-width:2px;')
    lines.append('    linkStyle default stroke:#556,stroke-width:1.2px;')
    lines.append('```')
    lines.append('')

    # --- детальная ER по кластерам ---
    lines.append('## 1. Детальные ER-диаграммы по кластерам')
    lines.append('')
    clusters = {}
    for nid, n in nodes.items():
        clusters.setdefault((n['system'], n['group']), []).append(n)

    idx = 0
    for (system, group), ns in sorted(clusters.items()):
        idx += 1
        ns = sorted(ns, key=lambda n: n['table'])
        lines.append(f'### 1.{idx} {systems[system]["title"]} — {group} '
                     f'({len(ns)} сущ.)')
        lines.append('')
        lines.append('```mermaid')
        lines.append('erDiagram')
        nset = {n['id'] for n in ns}
        printed = set()
        for n in ns:
            attrs = []
            for c in n['columns']:
                if c['pk']:
                    key = 'PK'
                elif c['fk']:
                    key = 'FK'
                elif c['unique']:
                    key = 'UK'
                else:
                    continue
                attrs.append((key, c))
            # если ключей нет, показываем первые 6 атрибутов
            shown = attrs if attrs else [('-', c) for c in n['columns'][:6]]
            shown = shown[:14]
            ru = n['ru']
            disp = n['table'] if ru == n['table'] else f"{n['table']} — {ru}"
            lines.append(f'    %% {disp} [{n["n_columns"]} атр.]')
            lines.append(f'    {mlabel(n["id"])} {{')
            for key, c in shown:
                txt = c['comment'] or c['ru'] or ''
                txt = txt.replace('"', "'").replace('\n', ' ')
                cm = f' "{txt}"' if txt else ''
                t = safe(c['type'].split('(')[0]) or 'column'
                k = key if key != '-' else ''
                lines.append(f'        {t} {c["name"]} {k}{cm}'.rstrip())
            lines.append('    }')
        for e in edges:
            if e['from'] in nset and e['to'] in nset:
                card = '||--|{' if e['cardinality'] == '1:N' else '||--||'
                act = f'FK {e["from_col"][0]}{" (" + e["on_delete"] + ")" if e["on_delete"] not in (None, "NO ACTION") else ""}'
                lines.append(f'    {mlabel(e["to"])} {card} {mlabel(e["from"])} : "{act}"')
                printed.add((e['from'], e['to']))
        for e in edges:
            if e['kind'] == 'logical' and (e['from'] in nset or e['to'] in nset):
                if (e['from'], e['to']) in printed:
                    continue
                other = e['to'] if e['from'] in nset else e['from']
                if other in nset:
                    continue
                lines.append(f'    %% внешняя: {e["from"]}.{e["from_col"][0]} -> {other}'
                             + (f' ({e.get("note")})' if e.get('note') else ''))
        lines.append('```')
        lines.append('')

    out_path.write_text('\n'.join(lines), encoding='utf-8')


def gen_dot(graph: dict, out_path: Path, systems: dict):
    nodes, edges = graph['nodes'], graph['edges']
    L = ['digraph entity_map {', '  graph [rankdir=LR, fontname="Segoe UI"];',
         '  node  [shape=box, fontname="Segoe UI", fontsize=11];',
         '  edge  [fontname="Segoe UI", fontsize=9];']
    for sid, s in systems.items():
        sub = [n for n in nodes.values() if n['system'] == sid]
        L.append(f'  subgraph cluster_{sid} {{ label="{s["title"]} ({sid})"; '
                 f'style=rounded; color="{s["color"]}";')
        for n in sorted(sub, key=lambda x: x['table']):
            label = f"{n['table']}\\n{n['ru']} | {n['n_columns']} атр."
            L.append(f'    "{n["id"]}" [label="{label}", color="{s["color"]}"];')
        L.append('  }')
    for e in edges:
        lbl = ','.join(e['from_col'])
        style = 'dashed' if e['kind'] == 'logical' else 'solid'
        color = '#c0392b' if e['cross'] else '#666'
        L.append(f'  "{e["from"]}" -> "{e["to"]}" [label="{lbl}", style={style}, '
                 f'color="{color}", penwidth={"2" if e["cross"] else "1"}];')
    L.append('}')
    out_path.write_text('\n'.join(L), encoding='utf-8')


def gen_cheatsheet(graph: dict, meta: dict, out_path: Path, systems: dict):
    nodes, edges = graph['nodes'], graph['edges']
    by_system = {}
    for n in nodes.values():
        by_system.setdefault(n['system'], {}).setdefault(n['group'], []).append(n)

    out = []
    out.append('# Шпаргалка системного аналитика: сущности и связи (Entity Map)')
    out.append('')
    out.append(f"_Сгенерировано {meta['generated']} из дампов: {', '.join(meta['sources'])}_")
    out.append('')
    out.append('Интерактивная версия: [entity_map.html](entity_map.html) · '
               'Mermaid: [mermaid_all.md](mermaid_all.md) · '
               'Машинально-читаемая модель: [entity_map.json](entity_map.json)')
    out.append('')
    out.append('Легенда: **PK** — первичный ключ · **FK** — внешний ключ (ссылка) · '
               '**UK** — уникальный · `→ Таблица` — целевая сущность ссылки.')
    out.append('')

    # кросс-системные
    out.append('## Кросс-системные связи (сквозные сущности)')
    out.append('')
    out.append('| Откуда | Колонка | Куда | Тип | Основание |')
    out.append('|---|---|---|---|---|')
    for e in sorted(edges, key=lambda x: (x['from'], x['to'])):
        if not e['cross']:
            continue
        src = nodes[e['from']]; dst = nodes[e['to']]
        kind = 'FK (в дампе)' if e['kind'] == 'fk' else \
            f"логическая ({e.get('confidence', '?')})"
        note = e.get('note') or ''
        out.append(f"| {src['system']}.**{src['table']}** ({src['ru']}) | "
                   f"`{','.join(e['from_col'])}` | "
                   f"{dst['system']}.**{dst['table']}** ({dst['ru']}) | "
                   f"{e['cardinality']} | {kind}. {note} |")
    out.append('')

    for sid, s in systems.items():
        groups = by_system.get(sid, {})
        ntab = sum(len(v) for v in groups.values())
        out.append(f'## {s["title"]} (`{sid}`) — {ntab} сущностей')
        out.append('')
        for group in sorted(groups):
            ns = sorted(groups[group], key=lambda n: n['table'])
            out.append(f'### {group}')
            out.append('')
            for n in ns:
                title = f'<code><b>{n["table"]}</b></code>'
                if n['ru'] != n['table']:
                    title += f' — {n["ru"]}'
                if n['table_comment']:
                    title += f'. <i>{n["table_comment"]}</i>'
                out.append(f'<details><summary>{title} <sub>({n["n_columns"]} атр., '
                           f'{n["degree"]} связей)</sub></summary>')
                out.append('')
                out.append('| Атрибут | Тип | Ключ | Описание |')
                out.append('|---|---|---|---|')
                for c in n['columns']:
                    key = []
                    if c['pk']: key.append('**PK**')
                    if c['fk']: key.append(f"FK→[{c['ref']}](#{sid.lower()}-{c['ref'].lower()})")
                    if c['unique'] and not c['pk']: key.append('UK')
                    if not c['nullable']: key.append('NOT NULL')
                    desc = c['comment'] or c['ru'] or ''
                    out.append(f"| `{c['name']}` | {c['type']} | {' '.join(key)} | {desc} |")
                out.append('')
                out.append('</details>')
                out.append('')
    out_path.write_text('\n'.join(out), encoding='utf-8')


def gen_html(graph: dict, meta: dict, template_path: Path, out_path: Path,
             systems: dict, vis_path: Path = None):
    tpl = template_path.read_text(encoding='utf-8')
    payload = json.dumps({'meta': meta,
                          'systems': {k: {'title': v['title'], 'color': v['color']}
                                      for k, v in systems.items()},
                          'nodes': graph['nodes'], 'edges': graph['edges']},
                         ensure_ascii=False)
    if '</script' in payload.lower():        # защита от выхода из тега <script>
        payload = payload.replace('</', '<\\/')
    html = tpl.replace('/*__DATA__*/null', payload)

    # встраиваем vis-network целиком: карта должна работать без интернета/CDN
    vis_path = vis_path or (template_path.parent / 'vis-network.min.js')
    if vis_path.exists():
        vis = vis_path.read_text(encoding='utf-8', errors='replace')
        if '</script' in vis.lower():
            vis = re.sub(r'</(script)', r'<\\/\1', vis, flags=re.I)
        html = html.replace('/*__VIS__*/', vis)
    else:
        print(f'  [warn] {vis_path.name} не найден — viewer будет грузить '
              f'vis-network с CDN')
    out_path.write_text(html, encoding='utf-8')


def load_prev(prev_json_path: Path):
    """Читает модель прошлой сборки (ДО перезаписи файла)."""
    if not prev_json_path.exists():
        return None
    try:
        prev = json.loads(prev_json_path.read_text(encoding='utf-8'))
        return prev.get('nodes', {}), prev.get('edges', [])
    except Exception as exc:
        print(f'  [diff] не удалось прочитать прошлую модель: {exc}')
        return None


def gen_diff(prev, graph: dict, out_path: Path):
    """Сравнение с предыдущей сборкой entity_map.json."""
    prev_nodes, prev_edges = ({}, []) if prev is None else prev
    lines = [f'# Diff карты сущностей: {datetime.datetime.now():%Y-%m-%d %H:%M}', '']
    if not prev_nodes:
        lines.append('Первая сборка — сравнение недоступно. '
                     'При следующей пересборке здесь появятся изменения схемы.')
        out_path.write_text('\n'.join(lines), encoding='utf-8')
        return
    cur_nodes = graph['nodes']
    added_n = sorted(set(cur_nodes) - set(prev_nodes))
    removed_n = sorted(set(prev_nodes) - set(cur_nodes))
    attr_changes = []
    for nid in sorted(set(cur_nodes) & set(prev_nodes)):
        c_cols = {c['name']: c for c in cur_nodes[nid]['columns']}
        p_cols = {c['name']: c for c in prev_nodes[nid]['columns']}
        for c in sorted(set(c_cols) - set(p_cols)):
            attr_changes.append(f'+ {nid}.{c} ({c_cols[c]["type"]})')
        for c in sorted(set(p_cols) - set(c_cols)):
            attr_changes.append(f'- {nid}.{c}')
        for c in sorted(set(c_cols) & set(p_cols)):
            if c_cols[c]['type'] != p_cols[c]['type']:
                attr_changes.append(f'~ {nid}.{c}: {p_cols[c]["type"]} -> {c_cols[c]["type"]}')
    ek = lambda e: (e['from'], tuple(e['from_col']), e['to'])
    prev_k = {ek(e) for e in prev_edges}
    cur_k = {ek(e) for e in graph['edges']}
    added_e = sorted(set(cur_k) - prev_k)
    removed_e = sorted(prev_k - cur_k)

    lines.append(f'## Таблицы: +{len(added_n)} / -{len(removed_n)}')
    for x in added_n: lines.append(f'- добавлена: `{x}`')
    for x in removed_n: lines.append(f'- удалена: `{x}`')
    lines.append('')
    lines.append(f'## Атрибуты: {len(attr_changes)} изменений')
    for x in attr_changes: lines.append(f'- {x}')
    lines.append('')
    lines.append(f'## Связи: +{len(added_e)} / -{len(removed_e)}')
    for a, fc, to in added_e: lines.append(f'- новая: `{a}.{",".join(fc)}` -> `{to}`')
    for a, fc, to in removed_e: lines.append(f'- потеряна: `{a}.{",".join(fc)}` -> `{to}`')
    out_path.write_text('\n'.join(lines), encoding='utf-8')


# ----------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description='Генератор карты связей сущностей')
    ap.add_argument('--dumps', default=None,
                    help='каталог с *.sql-дампами (по умолчанию ищет entity-map/dump, затем ../dump)')
    ap.add_argument('--out', default=str(HERE / 'out'))
    ap.add_argument('--inspect', action='store_true',
                    help='только сводка по распарсенным таблицам')
    args = ap.parse_args()

    dumps_dir = find_dumps_dir(args.dumps)
    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    systems = discover_systems(dumps_dir)
    if not systems:
        print(f'ОШИБКА: в {dumps_dir} нет ни одного *.sql дампа', file=sys.stderr)
        sys.exit(1)

    all_tables, system_of, sources, hashes = {}, {}, [], {}
    for sid, cfg in systems.items():
        f = dumps_dir / cfg['dump']
        print(f'Парсирование {f.name} ...')
        tables = parse_dump(f)
        all_tables[sid] = tables
        for t in tables:
            system_of.setdefault(t, []).append(sid)
        sources.append(f.name)
        hashes[f.name] = hashlib.sha1(f.read_bytes()).hexdigest()[:12]
        print(f'  -> {len(tables)} таблиц')
    print(f'Подсистемы: {", ".join(systems)}')

    graph = build_graph(all_tables, system_of)
    n_cross = sum(1 for e in graph['edges'] if e['cross'])
    n_logical = sum(1 for e in graph['edges'] if e['kind'] == 'logical')
    print(f'Граф: {len(graph["nodes"])} узлов, {len(graph["edges"])} рёбер '
          f'(кросс-системных {n_cross}, логических {n_logical})')

    for p in verify_hints(graph):
        print(f'  [hint!] {p}')

    if args.inspect:
        for sid, tables in all_tables.items():
            print(f'\n=== {sid} ===')
            for t in sorted(tables):
                print(f'  {t:42s} cols={len(tables[t]["columns"]):3d} '
                      f'pk={len(tables[t]["pk"])} fk={len(tables[t]["fk"])}')
        return

    meta = {
        'generated': datetime.datetime.now().strftime('%Y-%m-%d %H:%M'),
        'sources': sources,
        'dump_hashes': hashes,
        'counts': {'tables': len(graph['nodes']), 'edges': len(graph['edges']),
                   'cross': n_cross, 'logical': n_logical},
    }

    prev = load_prev(out_dir / 'entity_map.json')   # читаем ДО перезаписи!
    dump_json(graph, meta, out_dir / 'entity_map.json', systems)
    gen_html(graph, meta, HERE / 'viewer_template.tpl', out_dir / 'entity_map.html', systems)
    gen_mermaid(graph, out_dir / 'mermaid_all.md', systems)
    gen_dot(graph, out_dir / 'entity_map.dot', systems)
    gen_cheatsheet(graph, meta, out_dir / 'CHEATSHEET.md', systems)
    gen_diff(prev, graph, out_dir / 'diff_report.md')

    print('Артефакты в', out_dir)
    for f in sorted(out_dir.iterdir()):
        print(f'  {f.name:22s} {f.stat().st_size/1024:8.1f} KiB')


if __name__ == '__main__':
    main()
