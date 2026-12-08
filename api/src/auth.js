const { auth } = require('./firebase');

// La app envía el ID token de Firebase Auth: Authorization: Bearer <token>
async function requireUser(req, res, next) {
  const [scheme, token] = (req.headers.authorization || '').split(' ');
  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Falta el token de sesión.' });
  }
  try {
    const decoded = await auth.verifyIdToken(token);
    req.userId = decoded.uid;
  } catch {
    return res.status(401).json({ error: 'Token de sesión inválido o expirado.' });
  }
  next();
}

// El cambio de estado lo hace el personal de la cafetería, no el cliente.
function requireApiKey(req, res, next) {
  if (req.headers['x-api-key'] !== process.env.API_KEY) {
    return res.status(401).json({ error: 'Clave de API inválida.' });
  }
  next();
}

module.exports = { requireUser, requireApiKey };
