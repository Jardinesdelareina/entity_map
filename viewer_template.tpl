<!DOCTYPE html>
<html lang="ru">
<head>
<meta charset="utf-8">
<title>Entity Map</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<!-- vis-network встроена прямо в файл — карта работает офлайн -->
<script>/*__VIS__*/</script>
<style>
:root{
  --bg:#10141b; --panel:#171d28; --panel2:#1d2432; --line:#2a3450;
  --text:#dbe4f3; --muted:#8b98b3; --accent:#4ea1ff;
  --cross:#ff5b5b;
}
*{box-sizing:border-box; margin:0; padding:0}
html,body{height:100%}
body{background:var(--bg); color:var(--text);
  font:14px/1.45 "Segoe UI",system-ui,Roboto,Arial,sans-serif;
  display:grid; grid-template-rows:auto 1fr auto; grid-template-columns:280px 1fr 380px;
  grid-template-areas:"head head head" "side net info" "foot foot foot"; overflow:hidden}
header{grid-area:head; display:flex; align-items:center; gap:10px;
  padding:8px 14px; background:var(--panel); border-bottom:1px solid var(--line); flex-wrap:wrap}
header h1{font-size:15px; font-weight:600; margin-right:6px; white-space:nowrap}
header .ver{color:var(--muted); font-size:11px}
.search-wrap{position:relative; flex:1 1 320px; max-width:520px}
#search{width:100%; padding:7px 10px 7px 30px; border-radius:8px; border:1px solid var(--line);
  background:var(--panel2); color:var(--text); outline:none}
.search-wrap::before{content:"🔎"; position:absolute; left:8px; top:6px; opacity:.5; font-size:13px}
#sugg{position:absolute; top:110%; left:0; right:0; background:var(--panel2);
  border:1px solid var(--line); border-radius:8px; max-height:340px; overflow:auto;
  display:none; z-index:50; box-shadow:0 8px 24px #000a}
#sugg .it{padding:6px 10px; cursor:pointer; border-bottom:1px solid #222b3e}
#sugg .it:hover{background:#243050}
#sugg b{color:var(--accent)}
#sugg .col{color:var(--muted); font-size:12px}
.btn{background:var(--panel2); color:var(--text); border:1px solid var(--line);
  border-radius:7px; padding:6px 10px; cursor:pointer; font-size:12.5px; white-space:nowrap}
.btn:hover{border-color:var(--accent)}
.btn.on{background:#24406b; border-color:var(--accent)}
aside{background:var(--panel); overflow-y:auto; padding:8px 6px; border-right:1px solid var(--line)}
aside h2{grid-area:none; font-size:12px; text-transform:uppercase; letter-spacing:.06em;
  color:var(--muted); margin:10px 4px 6px}
.fgroup{margin:0 4px 10px; display:flex; flex-direction:column; gap:4px}
.fgroup label{display:flex; gap:7px; align-items:center; font-size:13px; cursor:pointer}
.dot{width:10px; height:10px; border-radius:50%; display:inline-block}
.sysblock{margin:4px}
.sysblock .syshead{display:flex; align-items:center; gap:7px; padding:6px 8px; border-radius:8px;
  cursor:pointer; font-weight:600; font-size:13px; user-select:none}
.sysblock .syshead:hover{background:var(--panel2)}
.grp{margin:2px 0 6px 10px}
.grp .ghead{color:var(--muted); font-size:11.5px; padding:3px 8px; cursor:pointer; user-select:none}
.ent{padding:3.5px 8px 3.5px 20px; cursor:pointer; border-radius:6px; font-size:12.5px;
  display:flex; justify-content:space-between; gap:6px; color:#c3cfe6}
.ent:hover{background:var(--panel2)}
.ent.sel{background:#24406b; color:#fff}
.ent .x{color:var(--cross); font-weight:700}
.ent .ru{color:var(--muted); font-size:11px; white-space:nowrap; overflow:hidden;
  text-overflow:ellipsis; max-width:120px}
#net{grid-area:net; position:relative; min-width:0; overflow:hidden}
#network{position:absolute; inset:0}
#net .legend{position:absolute; left:10px; bottom:10px; background:#171d28d9;
  border:1px solid var(--line); border-radius:8px; padding:8px 10px; font-size:11.5px; z-index:5}
.legend div{display:flex; align-items:center; gap:6px; margin:2px 0}
.legend .l{width:26px; height:0; border-top:2px solid #7f8db0}
.legend .l.cross{border-top:2px dashed var(--cross)}
.legend .l.logic{border-top:2px dashed #ffd166}
#hint{position:absolute; top:8px; left:50%; transform:translateX(-50%); background:#171d28e6;
  border:1px solid var(--line); padding:5px 14px; border-radius:16px; font-size:12px;
  color:var(--muted); z-index:5}
aside.info{grid-area:info; border-right:none; border-left:1px solid var(--line); padding:10px 12px}
.info .empty{color:var(--muted); margin-top:40px; text-align:center; font-size:13px}
.info h3{font-size:16px; margin-bottom:2px}
.chips{display:flex; gap:6px; flex-wrap:wrap; margin:6px 0 8px}
.chip{font-size:11px; padding:2px 8px; border-radius:10px; border:1px solid var(--line); color:var(--muted)}
.chip.sys{color:#fff; border:none}
.ru-name{color:#aebadf; font-size:13.5px; margin-bottom:4px}
.tcomment{color:var(--muted); font-size:12px; margin-bottom:8px}
.info input.filter{width:100%; padding:6px 8px; border-radius:7px; border:1px solid var(--line);
  background:var(--panel2); color:var(--text); margin:6px 0; outline:none}
table.attrs{width:100%; border-collapse:collapse; font-size:12px}
table.attrs th{color:var(--muted); font-weight:500; text-align:left; padding:4px 6px;
  border-bottom:1px solid var(--line); position:sticky; top:0; background:var(--panel)}
table.attrs td{padding:3.5px 6px; border-bottom:1px solid #202840; vertical-align:top}
table.attrs tr.hl{background:#24406b}
.badge{font-size:10px; padding:0 5px; border-radius:4px; margin-right:3px; white-space:nowrap}
.badge.pk{background:#5b3a02; color:#ffd166; border:1px solid #ffd16655}
.badge.fk{background:#0e3a2a; color:#57d9a3; border:1px solid #57d9a355}
.badge.uk{background:#242e52; color:#8fb3ff; border:1px solid #8fb3ff55}
.badge.nn{background:#3a1420; color:#ff8fa3; border:1px solid #ff8fa355}
.attr-name{font-family:Consolas,monospace; font-size:11.5px}
.attr-cmt{color:var(--muted)}
a.reflink{color:#57d9a3; text-decoration:none; cursor:pointer}
a.reflink:hover{text-decoration:underline}
.links{margin-top:10px}
.links h4{font-size:11.5px; text-transform:uppercase; color:var(--muted); margin:8px 0 4px}
.lk{padding:5px 8px; border:1px solid var(--line); border-radius:7px; margin:4px 0;
  font-size:12px; cursor:pointer; background:var(--panel2)}
.lk:hover{border-color:var(--accent)}
.lk .to{color:var(--accent)}
.lk.cross .to{color:var(--cross)}
.lk small{color:var(--muted)}
.btnrow{display:flex; gap:6px; flex-wrap:wrap; margin-top:10px}
footer{grid-area:foot; padding:5px 14px; background:var(--panel); border-top:1px solid var(--line);
  color:var(--muted); font-size:11.5px; display:flex; gap:16px; flex-wrap:wrap}
#modal{position:fixed; inset:0; background:#000b; display:none; z-index:100;
  align-items:center; justify-content:center}
#modal .box{background:var(--panel); border:1px solid var(--line); border-radius:10px;
  width:min(900px,92vw); max-height:86vh; display:flex; flex-direction:column}
#modal pre{padding:12px; overflow:auto; font-size:12px; flex:1; color:#c7e3ff}
#modal .mhead{display:flex; justify-content:space-between; align-items:center;
  padding:10px 12px; border-bottom:1px solid var(--line)}
::-webkit-scrollbar{width:9px;height:9px}
::-webkit-scrollbar-thumb{background:#2b3752;border-radius:6px}
::-webkit-scrollbar-track{background:transparent}
/* тултип графа: поверх стандартных стилей vis-network (селектор div.vis-tooltip),
   тёмный, многострочный */
body div.vis-tooltip{background:#171d28f5; border:1px solid var(--line); color:var(--text);
  font:12.5px/1.45 "Segoe UI",system-ui,Roboto,Arial,sans-serif; padding:6px 10px;
  border-radius:8px; box-shadow:0 6px 18px #0009; white-space:pre-line; max-width:320px}
</style>
</head>
<body>
<header>
  <h1>🗺 Entity Map</h1>
  <span class="ver" id="ver"></span>
  <div class="search-wrap">
    <input id="search" placeholder="Поиск сущности или атрибута…" autocomplete="off">
    <div id="sugg"></div>
  </div>
  <button class="btn" id="bFit" title="Вписать граф в экран">⛶ Вписать</button>
  <button class="btn on" id="bPhys" title="Физика раскладки">⚛ Физика</button>
  <button class="btn" id="bCross" title="Показать только кросс-системные связи">⇄ Только кросс</button>
  <button class="btn" id="bLogic" title="Скрыть логические (не-FK) связи">∅ Без логи.</button>
  <button class="btn" id="bServ" title="Показать таблицы из группы «Служебное»">📎 Служебное</button>
  <button class="btn" id="bMmd" title="ER-диаграмма Mermaid для видимых сущностей">⎘ Mermaid</button>
  <button class="btn" id="bReset" title="Сбросить позиции узлов">↺</button>
</header>

<aside id="side"></aside>

<main id="net">
  <div id="network"></div>
  <div id="hint">клик — атрибуты · двойной клик — фокус на связях · колесо — масштаб</div>
  <div class="legend">
    <div><span class="l"></span> FK внутри подсистемы</div>
    <div><span class="l cross"></span> связь между подсистемами</div>
    <div><span class="l logic"></span> логическая (по бизнес-ключу)</div>
  </div>
</main>

<aside class="info" id="info"><div class="empty">Выберите сущность,<br>чтобы увидеть атрибуты и связи</div></aside>

<footer>
  <span id="stTables"></span><span id="stEdges"></span>
  <span>обновлено: <b id="stDate"></b></span>
  <span id="stSrc"></span>
  <span style="margin-left:auto">пересборка: <code>python entity-map/build_map.py</code></span>
</footer>

<div id="modal"><div class="box">
  <div class="mhead"><b>Mermaid erDiagram (видимые сущности)</b>
    <span>
      <button class="btn" id="bCopy">⧉ Копировать</button>
      <button class="btn" id="bClose">✕</button>
    </span></div>
  <pre id="mmdCode"></pre>
</div></div>

<script>
'use strict';
window.onerror = function(msg, src, line){
  const d = document.createElement('div');
  d.style.cssText = 'position:fixed;left:8px;bottom:34px;z-index:9999;' +
    'background:#3a1420;color:#ff8fa3;border:1px solid #ff8fa3;border-radius:8px;' +
    'padding:8px 12px;font:12px Consolas,monospace;max-width:70vw';
  d.textContent = 'JS-ошибка: ' + msg + ' (строка ' + line + ')';
  document.body.appendChild(d);
};
const DATA = /*__DATA__*/null;

if (DATA === null) {
  window.onerror = null;
  const d = document.createElement('div');
  d.style.cssText = 'position:fixed;inset:0;z-index:9999;background:#10141b;' +
    'display:flex;align-items:center;justify-content:center;color:#e8edf7;' +
    'font:16px "Segoe UI",sans-serif;text-align:center;padding:24px;line-height:1.7';
  d.innerHTML = '⚠ Вы открыли <b>шаблон</b> вьюера, а не собранный файл.<br>' +
    'Данные и библиотека подставляются в шаблон при сборке.<br><br>' +
    'Откройте: <b style="color:#7fd1ff">entity-map/out/entity_map.html</b><br>' +
    'Если он устарел — запустите <b>entity-map\\rebuild.bat</b>';
  document.body.appendChild(d);
  throw new Error('template-not-built');
}

if (typeof vis === 'undefined' || !vis || !vis.Network) {
  const d = document.createElement('div');
  d.style.cssText = 'position:fixed;inset:0;z-index:9999;background:#10141b;' +
    'display:flex;align-items:center;justify-content:center;color:#ff8fa3;' +
    'font:16px "Segoe UI",sans-serif;text-align:center;padding:24px';
  d.innerHTML = '⚠ Не загрузилась библиотека визуализации vis-network.<br>' +
    'Пересоберите карту командой: <b>python entity-map/build_map.py</b> ' +
    '(она встраивает vis-network прямо в HTML).';
  document.body.appendChild(d);
}

const SYS = DATA.systems, NODES = DATA.nodes, EDGES = DATA.edges;
const sysColor = id => SYS[id] ? SYS[id].color : '#7f8db0';
const ESCMAP = {'&':'&','<':'<','>':'>','"':'"'};
const esc = s => String(s).replace(/[&<>"]/g, c => ESCMAP[c] || c);

/* ---------------- состояние фильтров ---------------- */
const state = {
  systems: new Set(Object.keys(SYS)),
  physOn: true,
  crossOnly: false, hideLogic: false, showService: false,
  hiddenGroups: {},       // "sys/group": true
  focus: null,            // id узла в режиме фокуса
  selected: null,
  hlAttr: null,           // {node, col}
};

/* ---------------- построение графа vis ---------------- */
/* Стартовые позиции подсистем: известные — вручную, новые — по кругу. */
/* Стартовые позиции подсистем — по кругу, чисто динамически:
   любое число подсистем (и любые имена) раскладываются равномерно. */
const SEED = {};
{
  const sids = Object.keys(SYS), n = Math.max(sids.length, 1);
  sids.forEach((sid, i) => {
    SEED[sid] = [Math.cos(i*2*Math.PI/n - Math.PI/2)*750,
                 Math.sin(i*2*Math.PI/n - Math.PI/2)*750];
  });
}
const savedPos = JSON.parse(localStorage.getItem('entity_map_pos') || 'null');
const savedZoom = JSON.parse(localStorage.getItem('entity_map_view') || 'null');

function lighten(hex, k){
  const n = parseInt(hex.slice(1),16), r=n>>16, g=(n>>8)&255, b=n&255;
  const f = c => Math.round(c + (255-c)*k);
  return `rgb(${f(r)},${f(g)},${f(b)})`;
}
function nodeSize(n){ return 12 + Math.min(22, n.degree*1.4 + Math.sqrt(n.n_columns)*1.6); }

const visNodes = [], visEdges = [];
for (const id in NODES){
  const n = NODES[id], c = sysColor(n.system), sd = SEED[n.system] || [0,0];
  const pos = savedPos && savedPos[id];
  visNodes.push({
    id, label: n.table,
    x: pos ? pos.x : sd[0] + (Math.random()-0.5)*380,
    y: pos ? pos.y : sd[1] + (Math.random()-0.5)*380,
    color: {background: lighten(c,0.78), border: c,
            highlight:{background:'#fff', border:c}},
    font: {color:'#e8eefc', size: Math.max(11, Math.min(16, 10 + n.degree*0.5)),
           face:'Segoe UI', strokeWidth:4, strokeColor:'#10141b'},
    size: nodeSize(n), shape:'box', margin:6, borderWidth: n.cross_degree?3:1.5,
    // тултип: только обычный текст (vis вставляет его как innerText — HTML-теги
    // показались бы как текст), переносы строк обеспечивает white-space:pre-line
    title: n.table + (n.ru !== n.table ? '\n' + n.ru : '') +
           '\n' + SYS[n.system].title + ' · ' + n.group +
           '\n' + n.n_columns + ' атрибутов · связей: ' + n.degree +
           (n.cross_degree ? '\nкросс-связей: ' + n.cross_degree : ''),
  });
}
EDGES.forEach((e,i)=>{
  const logic = e.kind==='logical';
  visEdges.push({
    id: 'e'+i, from: e.from, to: e.to,
    color: {color: e.cross ? '#ff5b5b' : (logic ? '#ffd166' : '#46536f'), opacity:0.85},
    dashes: logic ? [7,5] : false,
    width: e.cross ? 2.2 : 1.1,
    arrows: {to:{enabled:true, scaleFactor:0.45}},
    label: e.cross ? e.from_col.join(',') : undefined,
    font: {color:'#ffb3b3', size:10, strokeWidth:3, strokeColor:'#10141b', align:'middle'},
    smooth: {type:'continuous', roundness:0.35},
  });
});

const container = document.getElementById('network');
const nodesDS = new vis.DataSet(visNodes);
const edgesDS = new vis.DataSet(visEdges);
const network = new vis.Network(container, {
  nodes: nodesDS,
  edges: edgesDS,
}, {
  physics: {
    solver:'forceAtlas2Based',
    forceAtlas2Based:{gravitationalConstant:-70, centralGravity:0.006,
                      springLength:140, springConstant:0.035, damping:0.55},
    stabilization:{iterations:350, updateInterval:40},
    timestep: 0.45,
  },
  interaction:{hover:true, tooltipDelay:180, navigationButtons:false,
               multiselect:false, hoverConnectedEdges:true},
  nodes:{shapeProperties:{borderRadius:6}},
});

/* ---------------- синхронизация размеров ----------------
   vis-network фиксирует размер canvas в момент создания. Если после этого
   меняются размеры окна или шапки (grid-раскладка), canvas перестаёт
   совпадать с контейнером: граф «съезжает», а часть холста не реагирует
   на клики. Принудительно синхронизируем размеры. */
function syncSize(){
  const r = container.getBoundingClientRect();
  if (!r.width || !r.height) return;
  network.setSize(r.width + 'px', r.height + 'px');
  network.redraw();
}
if (window.ResizeObserver) new ResizeObserver(syncSize).observe(container);
window.addEventListener('resize', syncSize);
requestAnimationFrame(syncSize);

/* ---------------- видимость (фильтры + фокус) ---------------- */
function nodeVisible(id){
  const n = NODES[id];
  if (!state.systems.has(n.system)) return false;
  if (!state.showService && n.group === 'Служебное') return false;
  if (state.hiddenGroups[n.system+'/'+n.group]) return false;
  return true;
}
function edgeVisible(e){
  if (state.crossOnly && !e.cross) return false;
  if (state.hideLogic && e.kind==='logical') return false;
  if (!nodeVisible(e.from) || !nodeVisible(e.to)) return false;
  if (state.focus){
    const nb = neighbors(state.focus, 2);
    if (!nb.has(e.from) || !nb.has(e.to)) return false;
  }
  return true;
}
function neighbors(root, depth){
  const seen = new Set([root]);
  let front = [root];
  for (let d=0; d<depth; d++){
    const nx = [];
    for (const e of EDGES){
      if (front.includes(e.from) && !seen.has(e.to)) {seen.add(e.to); nx.push(e.to);}
      if (front.includes(e.to)   && !seen.has(e.from)) {seen.add(e.from); nx.push(e.from);}
    }
    front = nx;
  }
  return seen;
}
function applyFilters(){
  const dn = nodesDS, de = edgesDS;
  const vIds = new Set();
  for (const id in NODES){
    const v = nodeVisible(id);
    dn.update({id, hidden: !v});
    if (v) vIds.add(id);
  }
  const vE = [];
  EDGES.forEach((e,i)=>{
    const v = edgeVisible(e);
    de.update({id:'e'+i, hidden: !v});
    if (v) vE.push('e'+i);
  });
  // подсветка фокуса
  for (const id of vIds){
    if (state.focus){
      const inb = neighbors(state.focus,2);
      dn.update({id, opacity: inb.has(id) ? 1 : 0.15});
    } else dn.update({id, opacity:1});
  }
  document.getElementById('stTables').textContent =
    `сущностей: ${[...vIds].length} / ${Object.keys(NODES).length}`;
  document.getElementById('stEdges').textContent =
    `связей: ${vE.length} / ${EDGES.length}`;
}

/* ---------------- левая панель ---------------- */
function buildSidebar(){
  const side = document.getElementById('side');
  let html = '<h2>Подсистемы</h2><div class="fgroup">';
  for (const sid in SYS){
    html += `<label><input type="checkbox" data-sys="${sid}" ${state.systems.has(sid)?'checked':''}>
      <span class="dot" style="background:${SYS[sid].color}"></span>${esc(SYS[sid].title)}</label>`;
  }
  html += '</div>';
  for (const sid in SYS){
    if (!state.systems.has(sid)) continue;   // скрытые подсистемы не показываем
    const groups = {};
    for (const id in NODES){
      const n = NODES[id];
      if (n.system!==sid) continue;
      (groups[n.group] = groups[n.group] || []).push(n);
    }
    html += `<div class="sysblock"><div class="syshead" data-goto-sys="${sid}">
      <span class="dot" style="background:${SYS[sid].color}"></span>
      ${esc(SYS[sid].title)} <span style="color:var(--muted);font-weight:400">${Object.keys(groups).length} групп</span></div>`;
    for (const g of Object.keys(groups).sort()){
      const key = sid+'/'+g;
      const hid = state.hiddenGroups[key];
      html += `<div class="grp"><div class="ghead" data-gtoggle="${key}">${hid?'▸':'▾'} ${esc(g)} (${groups[g].length})</div>`;
      if (!hid) for (const n of groups[g].sort((a,b)=>a.table.localeCompare(b.table)))
        html += `<div class="ent${state.selected===n.id?' sel':''}" data-ent="${n.id}">
          <span>${n.table}${n.cross_degree?' <span class="x">⇄</span>':''}</span>
          <span class="ru">${esc(n.ru!==n.table?n.ru:'')}</span></div>`;
      html += '</div>';
    }
    html += '</div>';
  }
  side.innerHTML = html;
}
document.getElementById('side').addEventListener('click', ev=>{
  const sys = ev.target.closest('[data-sys]');
  const ent = ev.target.closest('[data-ent]');
  const gt  = ev.target.closest('[data-gtoggle]');
  const gs  = ev.target.closest('[data-goto-sys]');
  if (sys){ sys.checked ? state.systems.add(sys.dataset.sys) : state.systems.delete(sys.dataset.sys);
            buildSidebar(); applyFilters(); }
  else if (gt){ const k=gt.dataset.gtoggle;
    state.hiddenGroups[k] = !state.hiddenGroups[k];
    buildSidebar(); applyFilters(); }
  else if (ent){ selectNode(ent.dataset.ent, true); }
  else if (gs){ const sid=gs.dataset.gotoSys;
    const ids = Object.keys(NODES).filter(id=>NODES[id].system===sid && nodeVisible(id));
    if (ids.length) network.focus(ids[0], {scale:0.7, animation:true}); }
});

/* ---------------- правая панель ---------------- */
function edgeDesc(e){
  const out = [];
  const f = e.from.split('.')[1], t = e.to.split('.')[1];
  const dir = e.from === state.selected ? '→' : '←';
  const other = e.from === state.selected ? e.to : e.from;
  const n = NODES[other];
  out.push(`<div class="lk${e.cross?' cross':''}" data-ent="${other}"
     title="${esc(e.name||'')}">
    ${dir} <span class="to">${n.table}</span>
    <span style="color:var(--muted)">(${esc(n.ru!==n.table?n.ru:'')})</span><br>
    <small>${esc((e.from===state.selected? e.from_col : e.to_col).join(','))}
      ${e.from===state.selected?'→':'←'}
      ${esc((e.from===state.selected? e.to_col : e.from_col).join(','))}
      · ${e.kind==='fk'?'FK':'логическая'} · ${e.cardinality}
      ${e.on_delete && e.on_delete!=='NO ACTION' ? ' · ON DELETE '+e.on_delete : ''}
      ${e.cross?' · <b style="color:var(--cross)">кросс-системная</b>':''}
      ${e.confidence && e.confidence!=='manual' ? ' · достоверность: '+e.confidence : ''}
      ${e.note ? '<br>💡 '+esc(e.note) : ''}
  </div>`);
  return out.join('');
}
function selectNode(id, fly){
  state.selected = id;
  const n = NODES[id];
  state.hlAttr = null;
  const outs = EDGES.filter(e=>e.from===id);
  const ins  = EDGES.filter(e=>e.to===id);
  const info = document.getElementById('info');
  info.innerHTML = `
    <h3>${n.table}</h3>
    <div class="ru-name">${esc(n.ru!==n.table?n.ru:'')}</div>
    <div class="chips">
      <span class="chip sys" style="background:${sysColor(n.system)}">${esc(SYS[n.system].title)}</span>
      <span class="chip">${esc(n.group)}</span>
      <span class="chip">${n.n_columns} атр.</span>
      <span class="chip">${n.degree} связей</span>
      ${n.cross_degree?`<span class="chip" style="color:var(--cross)">${n.cross_degree} кросс</span>`:''}
    </div>
    ${n.table_comment?`<div class="tcomment">${esc(n.table_comment)}</div>`:''}
    <input class="filter" id="aFilter" placeholder="фильтр атрибутов…">
    <div style="max-height:38vh;overflow:auto">
    <table class="attrs"><thead><tr><th>Атрибут</th><th>Тип</th><th>Ключ</th><th>Описание</th></tr></thead>
    <tbody id="aBody">${attrsRows(n)}</tbody></table></div>
    <div class="links"><h4>Исходящие (${outs.length})</h4>
      ${outs.map(edgeDesc).join('')||'<small style="color:var(--muted)">нет</small>'}
      <h4>На неё ссылаются (${ins.length})</h4>
      ${ins.map(edgeDesc).join('')||'<small style="color:var(--muted)">нет</small>'}
    </div>
    <div class="btnrow">
      <button class="btn" id="bFocus">🎯 Фокус связей</button>
      <button class="btn" id="bMmd1">⎘ Mermaid: 1-hop</button>
      <button class="btn" id="bCopyT">⧉ имя таблицы</button>
    </div>`;
  info.querySelector('#aFilter').addEventListener('input', e=>{
    info.querySelector('#aBody').innerHTML = attrsRows(n, e.target.value);
  });
  info.querySelectorAll('[data-ent]').forEach(el=>
    el.addEventListener('click', ()=> selectNode(el.dataset.ent, true)));
  info.querySelector('#bFocus').addEventListener('click', ()=>{
    state.focus = state.focus===id ? null : id;
    applyFilters();
    if (state.focus){
      const nb = [...neighbors(id,2)];
      network.focus(id, {scale:0.9, animation:true});
    }
  });
  info.querySelector('#bMmd1').addEventListener('click', ()=>{
    showMermaid([...neighbors(id,1)]);
  });
  info.querySelector('#bCopyT').addEventListener('click', ()=>{
    navigator.clipboard && navigator.clipboard.writeText(id); });
  network.selectNodes([id]);
  if (fly) network.focus(id, {scale: Math.max(0.8, network.getScale()), animation:true});
  buildSidebar();
  history.replaceState(null, '', '#' + encodeURIComponent(id));
}
function attrsRows(n, q){
  q = (q||'').toLowerCase();
  return n.columns.filter(c => !q ||
      c.name.toLowerCase().includes(q) || (c.ru||'').toLowerCase().includes(q) ||
      (c.comment||'').toLowerCase().includes(q))
    .map(c=>{
      const badges =
        (c.pk?'<span class="badge pk">PK</span>':'') +
        (c.fk?'<span class="badge fk">FK</span>':'') +
        (c.unique&&!c.pk?'<span class="badge uk">UK</span>':'') +
        (!c.nullable?'<span class="badge nn">NN</span>':'');
      const desc = esc(c.comment || c.ru || '');
      return `<tr${state.hlAttr===c.name?' class="hl"':''}>
        <td class="attr-name">${esc(c.name)}</td>
        <td style="color:var(--muted);white-space:nowrap">${esc(c.type)}</td>
        <td>${badges}</td>
        <td class="attr-cmt">${desc}
          ${c.ref?`<a class="reflink" data-ref="${esc(c.ref)}">→ ${esc(c.ref)}</a>`:''}</td></tr>`;
    }).join('');
}
document.getElementById('info').addEventListener('click', ev=>{
  const r = ev.target.closest('[data-ref]');
  if (!r) return;
  const tgt = Object.keys(NODES).find(id =>
      id === state.selected.split('.')[0]+'.'+r.dataset.ref || id.split('.')[1]===r.dataset.ref);
  if (tgt) selectNode(tgt, true);
});

/* ---------------- события графа ---------------- */
network.on('click', p=>{ if (p.nodes.length) selectNode(p.nodes[0], false); });
network.on('doubleClick', p=>{
  if (!p.nodes.length) return;
  state.focus = state.focus===p.nodes[0] ? null : p.nodes[0];
  selectNode(p.nodes[0], true);
  applyFilters();
});
let saveTimer;
network.on('dragEnd', ()=>{ clearTimeout(saveTimer); saveTimer=setTimeout(savePositions,400); });
function savePositions(){
  const pos={}; for (const id in NODES){ const p=network.getPositions([id])[id];
    if (p) pos[id]={x:Math.round(p.x), y:Math.round(p.y)}; }
  localStorage.setItem('entity_map_pos', JSON.stringify(pos));
  localStorage.setItem('entity_map_view', JSON.stringify(network.getViewPosition()));
}
network.once('stabilizationIterationsDone', ()=>{
  syncSize();   // fit/moveTo считаются по актуальному размеру canvas
  if (savedZoom) network.moveTo({position: savedZoom, scale: 0.8});
  else network.fit({scale: 0.62, animation: {duration: 600, easingFunction: 'easeInOutQuad'}});
  applyFilters();
});

/* ---------------- панель управления ---------------- */
const $ = id => document.getElementById(id);
$('bFit').onclick = ()=> network.fit({animation:true});
$('bPhys').onclick = e=>{ state.physOn=!state.physOn;
  network.setOptions({physics:{enabled:state.physOn!==false}});
  e.target.classList.toggle('on', state.physOn!==false); };
$('bCross').onclick = e=>{ state.crossOnly=!state.crossOnly;
  e.target.classList.toggle('on', state.crossOnly); applyFilters(); };
$('bLogic').onclick = e=>{ state.hideLogic=!state.hideLogic;
  e.target.classList.toggle('on', state.hideLogic); applyFilters(); };
$('bServ').onclick = e=>{ state.showService=!state.showService;
  e.target.classList.toggle('on', state.showService); buildSidebar(); applyFilters(); };
$('bReset').onclick = ()=>{ localStorage.removeItem('entity_map_pos');
  localStorage.removeItem('entity_map_view'); location.reload(); };
$('bMmd').onclick = ()=>{
  const ids = Object.keys(NODES).filter(id=>nodeVisible(id) &&
      (!state.focus || neighbors(state.focus,1).has(id)));
  showMermaid(ids); };
$('bClose').onclick = ()=> $('modal').style.display='none';
$('modal').onclick = e=>{ if (e.target.id==='modal') $('modal').style.display='none'; };
$('bCopy').onclick = ()=>{ navigator.clipboard &&
  navigator.clipboard.writeText($('mmdCode').textContent);
  $('bCopy').textContent='✓ скопировано';
  setTimeout(()=>$('bCopy').textContent='⧉ Копировать', 1500); };

/* ---------------- Mermaid генерация на клиенте ---------------- */
const safe = s => s.replace(/[^0-9A-Za-z_]/g,'_');
function showMermaid(ids){
  const set = new Set(ids.filter(i=>NODES[i]));
  const L = ['erDiagram'];
  for (const id of set){
    const n = NODES[id];
    const show = n.columns.filter(c=>c.pk||c.fk||c.unique);
    const list = (show.length?show:n.columns).slice(0,14);
    L.push(`    %% ${n.table} — ${n.ru} [${SYS[n.system].title} / ${n.group}]`);
    L.push(`    ${safe(id.replace('.','_'))} {`);
    for (const c of list){
      const k = c.pk?'PK':(c.fk?'FK':(c.unique?'UK':''));
      const cm = (c.comment||c.ru||'').replace(/"/g,"'").replace(/\n/g,' ');
      const t = safe(c.type.split('(')[0]) || 'column';
      L.push(`        ${t} ${c.name}${k?' '+k:''}${cm?' "'+cm+'"':''}`);
    }
    L.push('    }');
  }
  for (const e of EDGES){
    if (!set.has(e.from)||!set.has(e.to)) continue;
    const card = e.cardinality==='1:N' ? '||--|{' : '||--||';
    L.push(`    ${safe(e.to.replace('.','_'))} ${card} ${safe(e.from.replace('.','_'))} : "${e.kind==='fk'?'FK':'log'} ${e.from_col.join(',')}"`);
  }
  $('mmdCode').textContent = L.join('\n');
  $('modal').style.display='flex';
}

/* ---------------- поиск ---------------- */
const idx = [];
for (const id in NODES){
  const n = NODES[id];
  idx.push({node:id, hay:(n.table+' '+n.ru+' '+(n.table_comment||'')).toLowerCase(), kind:'ent'});
  for (const c of n.columns)
    idx.push({node:id, col:c.name,
      hay:(c.name+' '+(c.ru||'')+' '+(c.comment||'')+' '+n.table).toLowerCase(), kind:'col'});
}
const searchEl = $('search'), suggEl = $('sugg');
searchEl.addEventListener('input', ()=>{
  const q = searchEl.value.trim().toLowerCase();
  if (q.length < 2){ suggEl.style.display='none'; return; }
  const ent = idx.filter(x=>x.kind==='ent' && x.hay.includes(q)).slice(0,10);
  const col = idx.filter(x=>x.kind==='col' && x.hay.includes(q)).slice(0,20);
  const html =
    ent.map(x=>`<div class="it" data-go="${x.node}"><b>${esc(NODES[x.node].table)}</b>
        <span class="col"> — ${esc(NODES[x.node].ru)} · ${esc(SYS[NODES[x.node].system].title)}</span></div>`).join('') +
    col.map(x=>`<div class="it" data-go="${x.node}" data-col="${esc(x.col)}">
        <span class="attr-name">${esc(x.col)}</span>
        <span class="col"> ∈ ${esc(x.node)}</span></div>`).join('');
  suggEl.innerHTML = html || '<div class="it" style="color:var(--muted)">ничего не найдено</div>';
  suggEl.style.display = 'block';
});
suggEl.addEventListener('click', ev=>{
  const it = ev.target.closest('[data-go]');
  if (!it) return;
  suggEl.style.display='none';
  if (state.hiddenGroups[NODES[it.dataset.go].system+'/'+NODES[it.dataset.go].group]){
    delete state.hiddenGroups[NODES[it.dataset.go].system+'/'+NODES[it.dataset.go].group];
    buildSidebar(); applyFilters();
  }
  state.hlAttr = it.dataset.col || null;
  selectNode(it.dataset.go, true);
  if (state.hlAttr){
    const info = document.getElementById('info');
    info.querySelector('#aBody').innerHTML = attrsRows(NODES[it.dataset.go]);
  }
});
searchEl.addEventListener('keydown', e=>{
  if (e.key==='Enter'){ const f = suggEl.querySelector('[data-go]');
    if (f) f.click(); }
  if (e.key==='Escape') suggEl.style.display='none';
});
document.addEventListener('click', e=>{ if (!e.target.closest('.search-wrap'))
  suggEl.style.display='none'; });

/* ---------------- шапка/подвал ---------------- */
$('ver').textContent = `${DATA.meta.counts.tables} таблиц · ${DATA.meta.counts.edges} связей`;
$('stDate').textContent = DATA.meta.generated;
$('stSrc').textContent = 'дампы: ' + DATA.meta.sources.join(', ');
buildSidebar();
applyFilters();

/* диплинк: entity_map.html#<подсистема>.<Таблица> — открыть сущность сразу */
const hsh = decodeURIComponent(location.hash.slice(1));
if (hsh && NODES[hsh]) setTimeout(()=>selectNode(hsh, true), 300);
</script>
</body>
</html>
