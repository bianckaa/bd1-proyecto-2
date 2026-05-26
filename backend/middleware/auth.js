/**
 * Middleware de autorizacion por sesion y rol.
 *
 * Uso:
 *   router.get('/', requireAuth, handler)
 *   router.post('/', loginRequired(['rol_admin', 'rol_gerente']), handler)
 */

const ROLES_VALIDOS = [
  'rol_admin',
  'rol_gerente',
  'rol_vendedor',
  'rol_bodeguero',
  'rol_auditor',
];

/**
 * requireAuth: solo verifica que haya sesion activa.
 */
function requireAuth(req, res, next) {
  if (req.session && req.session.userId) {
    return next();
  }
  return res.status(401).json({ error: 'No autorizado. Por favor inicia sesion.' });
}

/**
 * loginRequired(roles): verifica sesion activa Y que el rol del usuario este
 * incluido en la lista permitida. Si la lista esta vacia, equivale a requireAuth.
 *
 * Devuelve:
 *   401 -> sin sesion
 *   403 -> sesion valida pero rol no autorizado
 */
function loginRequired(roles = []) {
  // Validacion temprana: los nombres de rol pasados deben existir
  const rolesPermitidos = Array.isArray(roles) ? roles : [roles];
  for (const r of rolesPermitidos) {
    if (!ROLES_VALIDOS.includes(r)) {
      console.warn(`[auth] loginRequired recibio un rol desconocido: ${r}`);
    }
  }

  return function (req, res, next) {
    if (!req.session || !req.session.userId) {
      return res.status(401).json({ error: 'No autorizado. Por favor inicia sesion.' });
    }

    if (rolesPermitidos.length === 0) {
      return next();
    }

    if (rolesPermitidos.includes(req.session.userRol)) {
      return next();
    }

    return res.status(403).json({
      error: 'Acceso denegado: tu rol no tiene permisos para esta operacion.',
      rol_actual:    req.session.userRol,
      roles_requeridos: rolesPermitidos,
    });
  };
}

module.exports = { requireAuth, loginRequired, ROLES_VALIDOS };
