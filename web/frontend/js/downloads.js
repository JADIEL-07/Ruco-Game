// Descargas: version, peso real y novedades salen de downloads/release.json
// (lo genera `python tools/release.py` a partir de los archivos reales y docs/changelog.json).
const FALLBACK = {
  version: '',
  files: {
    windows: { file: 'downloads/RucoGame-Setup.exe', bytes: 0 },
    linux: { file: 'downloads/RucoGame-Linux.tar.gz', bytes: 0 },
    android: { file: 'downloads/RucoGame.apk', bytes: 0 },
  },
  changelog: [],
};

const MONTHS = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

function fmtDate(iso) {
  if (!iso) return '';
  const [y, m, d] = iso.split('-').map(Number);
  return `${d} ${MONTHS[m - 1]} ${y}`;
}

function fmtSize(bytes) {
  if (!bytes) return '—';
  return (bytes / 1048576).toLocaleString('es-CO', { minimumFractionDigits: 1, maximumFractionDigits: 1 }) + ' MB';
}

function applyRelease(rel) {
  document.querySelectorAll('[data-download]').forEach(btn => {
    const key = btn.dataset.download;
    const info = rel.files[key];
    const label = btn.querySelector('[data-label]');
    const sizeEl = document.querySelector(`[data-size="${key}"]`);
    if (info && info.file && info.bytes > 0) {
      btn.href = info.file;
      btn.setAttribute('download', '');
      btn.removeAttribute('aria-disabled');
      if (sizeEl) sizeEl.textContent = fmtSize(info.bytes);
      btn.addEventListener('click', () => {
        if (typeof triggerStadionConfettiExplosion === 'function') triggerStadionConfettiExplosion();
      });
    } else {
      btn.removeAttribute('href');
      btn.setAttribute('aria-disabled', 'true');
      if (label) label.textContent = 'Próximamente';
    }
  });

  document.querySelectorAll('[data-version]').forEach(el => {
    el.textContent = rel.version ? 'v' + rel.version : '';
  });
  document.querySelectorAll('[data-version-date]').forEach(el => {
    el.textContent = rel.date ? 'Actualizado el ' + fmtDate(rel.date) : '';
  });

  const box = document.getElementById('novedades-list');
  if (box && rel.changelog && rel.changelog.length) {
    box.innerHTML = '';
    rel.changelog.slice(0, 6).forEach((v, i) => {
      const card = document.createElement('div');
      card.className = 'rounded-2xl border-2 p-5 text-left ' + (i === 0 ? 'bg-slate-900/90 border-ruco-yellow/70' : 'bg-slate-900/60 border-slate-700');
      const head = document.createElement('div');
      head.className = 'flex flex-wrap items-center gap-3 mb-3';
      head.innerHTML = `<span class="font-arcade text-2xl ${i === 0 ? 'text-ruco-yellow' : 'text-sky-300'}">v${v.version}</span>` +
        `<span class="text-xs font-extrabold uppercase tracking-wider text-slate-400">${fmtDate(v.date)}</span>` +
        (i === 0 ? '<span class="bg-emerald-500/20 text-emerald-300 border border-emerald-400/50 px-2 py-0.5 rounded-md text-[11px] font-black uppercase">Última</span>' : '');
      card.appendChild(head);
      const ul = document.createElement('ul');
      ul.className = 'space-y-1.5 text-sm font-semibold text-slate-300 list-disc pl-5';
      v.items.forEach(t => {
        const li = document.createElement('li');
        li.textContent = t;
        ul.appendChild(li);
      });
      card.appendChild(ul);
      box.appendChild(card);
    });
  }
}

fetch('downloads/release.json', { cache: 'no-store' })
  .then(r => (r.ok ? r.json() : Promise.reject(new Error('release.json ' + r.status))))
  .then(applyRelease)
  .catch(() => applyRelease(FALLBACK));
