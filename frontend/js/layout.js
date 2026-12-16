document.addEventListener('DOMContentLoaded', async () => {
  const isLoginPage = /\/login\.html$/i.test(window.location.pathname);
  if (isLoginPage) return;

  const frontendPort = window.location.port;
  const isLocalFrontend = ['localhost', '127.0.0.1'].includes(window.location.hostname);
  const apiOrigin = isLocalFrontend && (!frontendPort || frontendPort === '5500')
    ? `${window.location.protocol}//${window.location.hostname}:8080`
    : window.location.origin;
  const apiBase = `${apiOrigin}/api`;
  const frontendRoot = getFrontendRoot();
  let user;
  try {
    const response = await fetch(`${apiBase}/auth/session`, { credentials: 'include' });
    if (response.status === 401) {
      window.location.replace(new URL(`${frontendRoot}login.html`, window.location.origin));
      return;
    }
    if (!response.ok) throw new Error(`Error HTTP ${response.status}`);
    const data = await response.json();
    user = data.user;
  } catch (error) {
    const main = document.querySelector('main');
    if (main) {
      main.innerHTML = '<div class="alert alert-danger" role="alert">No se pudo verificar la sesión. Confirma que el sistema esté iniciado e inténtalo de nuevo.</div>';
    }
    return;
  }

  if (!user) {
    window.location.replace(new URL(`${frontendRoot}login.html`, window.location.origin));
    return;
  }

  const path = window.location.pathname.toLowerCase();
  const isUsersPage = /\/usuarios(?:\/index\.html)?\/?$/.test(path);
  if (isUsersPage && user.rol !== 'Administrador') {
    window.location.replace(new URL(`${frontendRoot}dashboard/index.html`, window.location.origin));
    return;
  }

  const nav = document.querySelector('.navbar');
  const main = document.querySelector('main');
  if (!nav || !main) return;

  const nestedPage = /\/(?:dashboard|parcelas|variedades|cultivos|labores|cosechas|usuarios)\/index\.html$/i.test(path);
  const base = nestedPage ? '../' : '';
  const links = [
    { id: 'inicio', label: 'Inicio', icon: '⌂', href: `${base}index.html` },
    { id: 'dashboard', label: 'Dashboard', icon: '▦', href: `${base}dashboard/index.html` },
    { id: 'parcelas', label: 'Parcelas', icon: '▤', href: `${base}parcelas/index.html` },
    { id: 'variedades', label: 'Variedades', icon: '✿', href: `${base}variedades/index.html` },
    { id: 'cultivos', label: 'Cultivos', icon: '♧', href: `${base}cultivos/index.html` },
    { id: 'labores', label: 'Labores agrícolas', icon: '⚒', href: `${base}labores/index.html` },
    { id: 'cosechas', label: 'Cosechas', icon: '◉', href: `${base}cosechas/index.html` }
  ];
  if (user.rol === 'Administrador') {
    links.push({ id: 'usuarios', label: 'Usuarios', icon: '♙', href: `${base}usuarios/index.html` });
  }

  const section = path.match(/\/(dashboard|parcelas|variedades|cultivos|labores|cosechas|usuarios)(?:\/index\.html|\.html)?\/?$/);
  const activeId = section ? section[1] : 'inicio';

  nav.classList.add('app-sidebar');
  nav.setAttribute('aria-label', 'Navegación principal');
  nav.innerHTML = `
    <a class="sidebar-brand" href="${base}index.html">
      <span class="sidebar-brand-mark" aria-hidden="true">👤</span>
      <span>Agro Core<small>Nucleo de Gestión Agrícola</small></span>
    </a>
    <p class="sidebar-heading">MENÚ PRINCIPAL</p>
    <div class="sidebar-nav">
      ${links.map(link => `
        <a class="sidebar-link${link.id === activeId ? ' active' : ''}" href="${link.href}"${link.id === activeId ? ' aria-current="page"' : ''}>
          <span class="sidebar-icon" aria-hidden="true">${link.icon}</span>
          <span>${link.label}</span>
        </a>
      `).join('')}
    </div>
    <div class="sidebar-footer">
      <strong>${escapeHtml(user.nombre_completo)}</strong>
      <span>${escapeHtml(user.rol)}</span>
      <button class="sidebar-logout" type="button" id="cerrarSesion">Cerrar sesión</button>
    </div>
  `;
  main.classList.add('app-main');

  document.getElementById('cerrarSesion').addEventListener('click', async () => {
    try {
      const response = await fetch(`${apiBase}/auth/logout`, {
        method: 'POST',
        credentials: 'include'
      });
      if (!response.ok) throw new Error(`Error HTTP ${response.status}`);
      window.location.replace(new URL('/login.html', window.location.origin));
    } catch (error) {
      const alert = document.createElement('div');
      alert.className = 'alert alert-danger';
      alert.textContent = 'No se pudo cerrar la sesión. Inténtalo de nuevo.';
      main.prepend(alert);
    }
  });
});

function escapeHtml(value) {
  return String(value ?? '').replace(/[&<>"']/g, character => ({
    '&': '&amp;',
    '<': '&lt;',
    '>': '&gt;',
    '"': '&quot;',
    "'": '&#39;'
  }[character]));
}

function getFrontendRoot() {
  const path = window.location.pathname;
  const frontendMarker = path.toLowerCase().lastIndexOf('/frontend/');
  if (frontendMarker >= 0) {
    return path.slice(0, frontendMarker + '/frontend/'.length);
  }
  return '/';
}
