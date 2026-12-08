const { Router } = require('express');
const { db, FieldValue } = require('../firebase');
const { requireUser } = require('../auth');

const router = Router();

// POST /tokens  { token }
// El token es el id del documento: si otro usuario inicia sesión en el mismo
// dispositivo, el token pasa a ser suyo.
router.post('/', requireUser, async (req, res) => {
  const token = req.body?.token;
  if (typeof token !== 'string' || token.trim() === '' || token.includes('/')) {
    return res.status(400).json({ error: 'El campo "token" es obligatorio.' });
  }

  await db.collection('tokens').doc(token).set({
    userId: req.userId,
    updatedAt: FieldValue.serverTimestamp(),
  });
  res.status(201).json({ mensaje: 'Token registrado.' });
});

module.exports = router;
