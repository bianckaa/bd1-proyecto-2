/**
 * Middleware de autorizacion por sesion.
 * Protege cualquier ruta que requiera usuario autenticado.
 */
function requireAuth(req, res, next) {
  if (req.session && req.session.userId) {
    return next();
  }
  return res.status(401).json({ error: 'No autorizado. Por favor inicia sesion.' });
}

module.exports = { requireAuth };
