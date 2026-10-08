// Configuracion de descargas. Cuando tengas los archivos, copialos a
// web/frontend/downloads/ y cambia `file` (null = "Proximamente").
const RUCO_DOWNLOADS = {
  version: '0.5.1',
  windows: { file: 'downloads/RucoGame-Setup.exe', size: '34 MB' },
  linux: { file: 'downloads/RucoGame-Linux.tar.gz', size: '30 MB' },
  android: { file: 'downloads/RucoGame.apk', size: '34 MB' },
};

document.querySelectorAll('[data-download]').forEach(btn => {
  const info = RUCO_DOWNLOADS[btn.dataset.download];
  const label = btn.querySelector('[data-label]');
  const sizeEl = document.querySelector(`[data-size="${btn.dataset.download}"]`);

  if (info && info.file) {
    btn.href = info.file;
    btn.setAttribute('download', '');
    if (sizeEl && info.size) sizeEl.textContent = info.size;
    btn.addEventListener('click', () => {
      if (typeof triggerStadionConfettiExplosion === 'function') triggerStadionConfettiExplosion();
    });
  } else {
    btn.removeAttribute('href');
    btn.setAttribute('aria-disabled', 'true');
    if (label) label.textContent = 'Próximamente';
  }
});

const versionEl = document.getElementById('game-version');
if (versionEl) versionEl.textContent = 'v' + RUCO_DOWNLOADS.version;
