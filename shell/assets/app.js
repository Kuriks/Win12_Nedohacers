const lock = document.getElementById('lock');
const startMenu = document.getElementById('startMenu');
const searchPanel = document.getElementById('searchPanel');
const commandPalette = document.getElementById('commandPalette');
const win = document.getElementById('window');
const quickPanel = document.getElementById('quickPanel');
const widgetsPanel = document.getElementById('widgetsPanel');
const notifPanel = document.getElementById('notifPanel');
const powerMenu = document.getElementById('powerMenu');

const winTitle = document.getElementById('winTitle');
const winBody = document.getElementById('winBody');
const timeEl = document.getElementById('time');
const dateEl = document.getElementById('date');
const clockEl = document.getElementById('clock');
const startGrid = document.getElementById('startGrid');
const startSearch = document.getElementById('startSearch');
const globalSearch = document.getElementById('globalSearch');
const searchResults = document.getElementById('searchResults');
const paletteInput = document.getElementById('paletteInput');
const paletteResults = document.getElementById('paletteResults');
const notifList = document.getElementById('notifList');

let startY = null;
let appData = {};
let dragging = false;
let dragOffset = { x: 0, y: 0 };

const themes = {
  aurora: { bg1: '#081229', bg2: '#152b52', panelA: 0.62 },
  sunset: { bg1: '#2b1120', bg2: '#5a2d2b', panelA: 0.64 },
  midnight: { bg1: '#050811', bg2: '#0d1730', panelA: 0.68 }
};

function fmtNow() {
  const d = new Date();
  const t = d.toLocaleTimeString('ru-RU', { hour: '2-digit', minute: '2-digit' });
  const dt = d.toLocaleDateString('ru-RU', { weekday: 'long', day: 'numeric', month: 'long' });
  timeEl.textContent = t;
  dateEl.textContent = dt;
  clockEl.textContent = t;
}
setInterval(fmtNow, 1000);
fmtNow();

function hidePanels() { [startMenu, searchPanel, commandPalette, quickPanel, widgetsPanel, notifPanel, powerMenu].forEach(p => p.classList.remove('show')); }
function unlock() { lock.classList.add('hidden'); }
function notify(title, text) {
  const n = document.createElement('div');
  n.className = 'notif';
  n.innerHTML = `<strong>${title}</strong><div style="opacity:.85">${text}</div>`;
  notifList.prepend(n);
}

function normalizeUrl(v) {
  const s = (v || '').trim();
  if (!s) return 'https://example.com';
  if (/^https?:\/\//i.test(s)) return s;
  return 'https://' + s;
}

function applyTheme(name) {
  const t = themes[name] || themes.aurora;
  document.documentElement.style.setProperty('--bg1', t.bg1);
  document.documentElement.style.setProperty('--bg2', t.bg2);
  document.documentElement.style.setProperty('--panel', `rgba(16,25,44,${t.panelA})`);
  localStorage.setItem('win12_theme', name);
  notify('Theme', `Тема: ${name}`);
}

function initBrowserControls() {
  const frame = document.getElementById('browserFrame');
  const url = document.getElementById('browserUrl');
  const go = document.getElementById('browserGo');
  if (!frame || !url || !go) return;

  const nav = () => {
    const target = normalizeUrl(url.value);
    url.value = target;
    frame.src = target;
    notify('Browser', `Открыт: ${target}`);
  };

  go.onclick = nav;
  url.onkeydown = (e) => { if (e.key === 'Enter') nav(); };

  winBody.querySelectorAll('[data-browser-action]').forEach(btn => {
    btn.addEventListener('click', () => {
      const a = btn.getAttribute('data-browser-action');
      try {
        if (a === 'back') frame.contentWindow.history.back();
        if (a === 'forward') frame.contentWindow.history.forward();
        if (a === 'reload') frame.contentWindow.location.reload();
      } catch {
        frame.src = frame.src;
      }
    });
  });
}

function initNotes() {
  const el = document.getElementById('notesEditor');
  if (!el) return;
  el.value = localStorage.getItem('win12_notes') || el.value;
  el.addEventListener('input', () => localStorage.setItem('win12_notes', el.value));
}

function setWindowState(mode) {
  if (mode === 'min') { win.classList.remove('show'); return; }
  if (mode === 'max') {
    const isMax = win.dataset.max === '1';
    win.dataset.max = isMax ? '0' : '1';
    if (isMax) {
      win.style.left = '50%'; win.style.top = '52%'; win.style.transform = 'translate(-50%,-50%)';
      win.style.width = 'min(1150px,95vw)'; win.style.height = 'min(760px,88vh)';
    } else {
      win.style.left = '16px'; win.style.top = '16px'; win.style.transform = 'none';
      win.style.width = 'calc(100vw - 32px)'; win.style.height = 'calc(100vh - 90px)';
    }
  }
}

function appNames() { return Object.keys(appData); }

function openApp(name) {
  const app = appData[name] || { title: 'App', body: '<div class="card">Нет данных</div>' };
  winTitle.textContent = app.title;
  winBody.innerHTML = app.body;
  win.classList.add('show');
  hidePanels();
  if (name === 'browser') initBrowserControls();
  if (name === 'notes') initNotes();
}

function renderTiles(filter = '') {
  const q = filter.toLowerCase().trim();
  const names = appNames().filter(n => !q || (appData[n].title || n).toLowerCase().includes(q));
  startGrid.innerHTML = names.map(n => `<div class="appTile" data-app="${n}">${(appData[n]?.title || n)}</div>`).join('');
  startGrid.querySelectorAll('[data-app]').forEach(el => el.addEventListener('click', () => openApp(el.getAttribute('data-app'))));
}

function renderSearch(filter = '') {
  const q = filter.toLowerCase().trim();
  const names = appNames().filter(n => !q || (appData[n].title || n).toLowerCase().includes(q));
  searchResults.innerHTML = names.map(n => `<div class="result" data-app="${n}">${appData[n].title}</div>`).join('') || '<div class="result">Ничего не найдено</div>';
  searchResults.querySelectorAll('[data-app]').forEach(el => el.addEventListener('click', () => openApp(el.getAttribute('data-app'))));
}

function renderPalette(filter = '') {
  const q = filter.toLowerCase().trim();
  const commands = [
    { key: 'cmd:widgets', title: 'Открыть виджеты' },
    { key: 'cmd:notifications', title: 'Открыть уведомления' },
    { key: 'cmd:quick', title: 'Открыть быстрые настройки' },
    ...appNames().map(n => ({ key: `app:${n}`, title: appData[n].title }))
  ].filter(x => !q || x.title.toLowerCase().includes(q));

  paletteResults.innerHTML = commands.map(c => `<div class="result" data-cmd="${c.key}">${c.title}</div>`).join('') || '<div class="result">Ничего не найдено</div>';
  paletteResults.querySelectorAll('[data-cmd]').forEach(el => el.addEventListener('click', () => {
    const cmd = el.getAttribute('data-cmd');
    if (cmd.startsWith('app:')) openApp(cmd.slice(4));
    if (cmd === 'cmd:widgets') { hidePanels(); widgetsPanel.classList.add('show'); }
    if (cmd === 'cmd:notifications') { hidePanels(); notifPanel.classList.add('show'); }
    if (cmd === 'cmd:quick') { hidePanels(); quickPanel.classList.add('show'); }
  }));
}

function bindToggles() {
  document.querySelectorAll('.toggle').forEach(t => t.addEventListener('click', () => t.classList.toggle('is-on')));
  const bright = document.getElementById('brightness');
  const glass = document.getElementById('glass');
  if (bright) bright.oninput = () => { document.body.style.filter = `brightness(${bright.value}%)`; };
  if (glass) glass.oninput = () => { document.documentElement.style.setProperty('--panel', `rgba(16,25,44,${Number(glass.value)/100})`); };

  document.querySelectorAll('.theme-btn').forEach(btn => btn.addEventListener('click', () => applyTheme(btn.dataset.theme)));
  applyTheme(localStorage.getItem('win12_theme') || 'aurora');
}

function seedWidgets() {
  const wStatus = document.getElementById('wStatus');
  const wWeather = document.getElementById('wWeather');
  let i = 0;
  const weather = ['+22° / Ясно', '+21° / Облачно', '+23° / Солнечно'];
  setInterval(() => {
    i = (i + 1) % weather.length;
    if (wWeather) wWeather.textContent = weather[i];
    if (wStatus) wStatus.textContent = `CPU: ${10 + i * 7}% / RAM: ${47 + i * 4}%`;
  }, 5000);
}

function bindWindowDrag() {
  const head = document.getElementById('winHead');
  head.addEventListener('mousedown', (e) => {
    if (e.target.tagName === 'BUTTON') return;
    dragging = true;
    win.style.transform = 'none';
    if (!win.style.left) {
      const rect = win.getBoundingClientRect();
      win.style.left = `${rect.left}px`;
      win.style.top = `${rect.top}px`;
    }
    const rect = win.getBoundingClientRect();
    dragOffset.x = e.clientX - rect.left;
    dragOffset.y = e.clientY - rect.top;
  });
  document.addEventListener('mousemove', (e) => {
    if (!dragging) return;
    win.style.left = `${e.clientX - dragOffset.x}px`;
    win.style.top = `${e.clientY - dragOffset.y}px`;
  });
  document.addEventListener('mouseup', () => { dragging = false; });
}

function bindStatic() {
  document.addEventListener('keydown', e => {
    if (e.key === 'Enter') unlock();
    if (e.key === 'Escape') { hidePanels(); win.classList.remove('show'); }
    if ((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === 'k') {
      e.preventDefault();
      const show = !commandPalette.classList.contains('show');
      hidePanels();
      commandPalette.classList.toggle('show', show);
      if (show) { paletteInput.focus(); renderPalette(paletteInput.value); }
    }
  });
  document.addEventListener('mousedown', e => startY = e.clientY);
  document.addEventListener('mouseup', e => { if (startY !== null && (startY - e.clientY) > 80) unlock(); startY = null; });

  document.getElementById('startBtn').onclick = () => { startMenu.classList.toggle('show'); searchPanel.classList.remove('show'); commandPalette.classList.remove('show'); quickPanel.classList.remove('show'); widgetsPanel.classList.remove('show'); notifPanel.classList.remove('show'); };
  document.getElementById('searchBtn').onclick = () => { searchPanel.classList.toggle('show'); startMenu.classList.remove('show'); commandPalette.classList.remove('show'); quickPanel.classList.remove('show'); widgetsPanel.classList.remove('show'); notifPanel.classList.remove('show'); globalSearch.focus(); };
  document.getElementById('widgetsBtn').onclick = () => { widgetsPanel.classList.toggle('show'); startMenu.classList.remove('show'); searchPanel.classList.remove('show'); commandPalette.classList.remove('show'); quickPanel.classList.remove('show'); notifPanel.classList.remove('show'); };
  document.getElementById('quickBtn').onclick = () => { quickPanel.classList.toggle('show'); startMenu.classList.remove('show'); searchPanel.classList.remove('show'); commandPalette.classList.remove('show'); widgetsPanel.classList.remove('show'); notifPanel.classList.remove('show'); };
  document.getElementById('notifBtn').onclick = () => { notifPanel.classList.toggle('show'); startMenu.classList.remove('show'); searchPanel.classList.remove('show'); commandPalette.classList.remove('show'); quickPanel.classList.remove('show'); widgetsPanel.classList.remove('show'); };

  document.getElementById('powerBtn').onclick = () => {
    const show = !powerMenu.classList.contains('show');
    powerMenu.classList.toggle('show', show);
    if (show) {
      powerMenu.style.left = '24px';
      powerMenu.style.bottom = '84px';
    }
  };

  document.querySelectorAll('.power-action').forEach(btn => btn.onclick = () => notify('Power', `${btn.dataset.power} (демо-режим)`));

  document.getElementById('closeWin').onclick = () => win.classList.remove('show');
  document.getElementById('minWin').onclick = () => setWindowState('min');
  document.getElementById('maxWin').onclick = () => setWindowState('max');

  startSearch.oninput = () => renderTiles(startSearch.value);
  globalSearch.oninput = () => renderSearch(globalSearch.value);
  paletteInput.oninput = () => renderPalette(paletteInput.value);

  document.querySelectorAll('.icon,[data-app].tb-app').forEach(el => el.addEventListener('click', () => openApp(el.getAttribute('data-app'))));
}

fetch('assets/apps.json')
  .then(r => r.json())
  .then(json => {
    appData = json;
    renderTiles();
    renderSearch();
    renderPalette();
    bindToggles();
    seedWidgets();
    bindStatic();
    bindWindowDrag();
    notify('Windows 12 Shell', 'Система готова к работе');
    notify('Подсказка', 'Ctrl+K — командная палитра');
  })
  .catch(() => {
    appData = { about: { title: 'Ошибка', body: '<div class="card">Не удалось загрузить apps.json</div>' } };
    renderTiles();
    bindStatic();
    notify('Ошибка', 'apps.json не найден');
  });
