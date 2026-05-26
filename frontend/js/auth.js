/*
 * frontend/js/auth.js
 * Helper global para autenticacion y control de acceso por rol.
 *
 * Uso minimo en cada pagina protegida (DESPUES de cargar el DOM y el sidebar):
 *
 *   <script src="js/auth.js"></script>
 *   <script>
 *     Auth.bootstrap('productos.html');   // 'dashboard.html' / 'ventas.html' / etc.
 *   </script>
 *
 * bootstrap() hace todo: verifica sesion, valida rol, oculta items del menu
 * que el usuario no puede usar, pinta nombre+rol en el topbar y cablea logout.
 */

window.Auth = (function () {
  const PERMISOS_RUTA = {
    'dashboard.html':   ['rol_admin', 'rol_gerente', 'rol_vendedor', 'rol_bodeguero', 'rol_auditor'],
    'productos.html':   ['rol_admin', 'rol_gerente', 'rol_vendedor', 'rol_bodeguero'],
    'categorias.html':  ['rol_admin', 'rol_gerente', 'rol_bodeguero'],
    'proveedores.html': ['rol_admin', 'rol_gerente', 'rol_bodeguero'],
    'clientes.html':    ['rol_admin', 'rol_gerente', 'rol_vendedor'],
    'empleados.html':   ['rol_admin', 'rol_gerente'],
    'ventas.html':      ['rol_admin', 'rol_gerente', 'rol_vendedor'],
    'reportes.html':    ['rol_admin', 'rol_gerente', 'rol_auditor'],
    'usuarios.html':    ['rol_admin'],
    'stock.html':       ['rol_admin', 'rol_bodeguero'],
  };

  const NOMBRE_ROL = {
    rol_admin:     'Administrador',
    rol_gerente:   'Gerente',
    rol_vendedor:  'Vendedor',
    rol_bodeguero: 'Bodeguero',
    rol_auditor:   'Auditor',
  };

  const COLOR_ROL = {
    rol_admin:     '#d63031',
    rol_gerente:   '#0984e3',
    rol_vendedor:  '#00b894',
    rol_bodeguero: '#fdcb6e',
    rol_auditor:   '#6c5ce7',
  };

  async function me() {
    try {
      const res = await fetch('/api/auth/me');
      if (!res.ok) return null;
      return await res.json();
    } catch (_) {
      return null;
    }
  }

  async function logout() {
    await fetch('/api/auth/logout', { method: 'POST' });
    window.location.href = '/index.html';
  }

  /**
   * Auto-cablea data-permiso desde el href de cada link del sidebar.
   */
  function autoTagNavLinks() {
    document.querySelectorAll('#sidebar a').forEach((a) => {
      if (a.hasAttribute('data-permiso')) return;
      const href = a.getAttribute('href') || '';
      const file = href.split('/').pop().split('?')[0].split('#')[0];
      if (file && PERMISOS_RUTA[file]) a.setAttribute('data-permiso', file);
    });
  }

  function renderNavbar(user) {
    if (!user) return;

    // Nombre del usuario en topbar (compat: userName o userEmail)
    const elName   = document.getElementById('userName')   || document.getElementById('userEmail');
    const elAvatar = document.getElementById('userAvatar');

    if (elName)   elName.textContent   = user.nombre || user.username || user.email;
    if (elAvatar) elAvatar.textContent = (user.nombre || user.username || '?').charAt(0).toUpperCase();

    // Inyectar badge de rol junto al nombre si no existe
    let elRol = document.getElementById('userRol');
    if (!elRol && elName && elName.parentNode) {
      elRol = document.createElement('span');
      elRol.id = 'userRol';
      elRol.style.cssText = 'display:inline-block;margin-left:8px;padding:2px 8px;border-radius:10px;font-size:.72rem;font-weight:600;color:#fff;letter-spacing:.3px;';
      elName.parentNode.insertBefore(elRol, elName.nextSibling);
    }
    if (elRol) {
      elRol.textContent      = (NOMBRE_ROL[user.rol] || user.rol).toUpperCase();
      elRol.style.background = COLOR_ROL[user.rol] || '#636e72';
    }

    // Ocultar items del menu segun rol
    autoTagNavLinks();
    document.querySelectorAll('[data-permiso]').forEach((el) => {
      const target = el.getAttribute('data-permiso');
      const roles  = PERMISOS_RUTA[target] || [];
      el.style.display = roles.includes(user.rol) ? '' : 'none';
    });
  }

  function wireLogout() {
    const btn = document.getElementById('btnLogout');
    if (btn) btn.addEventListener('click', (e) => { e.preventDefault(); logout(); });
  }

  /**
   * bootstrap(pagina): metodo unico para usar en cada HTML protegido.
   *   - Verifica sesion (redirige a /index.html si no hay).
   *   - Verifica que el rol pueda ver la pagina (redirige a 403 si no).
   *   - Renderiza nombre+rol en topbar y oculta items del menu.
   *   - Cablea el boton #btnLogout.
   *
   * Retorna el objeto user (para que la pagina lo use si quiere).
   */
  async function bootstrap(pagina) {
    const user = await me();
    if (!user) { window.location.href = '/index.html'; return null; }

    const rolesPermitidos = PERMISOS_RUTA[pagina];
    if (rolesPermitidos && !rolesPermitidos.includes(user.rol)) {
      window.location.href = '/acceso-denegado.html';
      return null;
    }

    renderNavbar(user);
    wireLogout();
    return user;
  }

  return { me, logout, bootstrap, renderNavbar, PERMISOS_RUTA, NOMBRE_ROL };
})();
