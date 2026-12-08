const { Router } = require('express');
const { db } = require('../firebase');
const { requireUser } = require('../auth');
const { notificarUsuario } = require('../push');

const router = Router();

// POST /notificaciones/compra  { pedidoId }
router.post('/compra', requireUser, async (req, res) => {
  const pedidoId = req.body?.pedidoId;
  if (typeof pedidoId !== 'string' || pedidoId.trim() === '' || pedidoId.includes('/')) {
    return res.status(400).json({ error: 'El campo "pedidoId" es obligatorio.' });
  }

  const pedido = await db.collection('pedidos').doc(pedidoId).get();
  if (!pedido.exists || pedido.data().userId !== req.userId) {
    return res.status(404).json({ error: 'Pedido no encontrado.' });
  }

  const total = Number(pedido.data().total).toFixed(2);
  const resultado = await notificarUsuario(req.userId, {
    titulo: 'Compra confirmada',
    cuerpo: `Tu pedido por $${total} fue registrado. Te avisaremos cuando esté listo.`,
    tipo: 'compra',
    pedidoId,
  });
  res.status(201).json(resultado);
});

// GET /notificaciones  -> historial del usuario autenticado
router.get('/', requireUser, async (req, res) => {
  const snapshot = await db
    .collection('notificaciones')
    .where('userId', '==', req.userId)
    .get();

  const notificaciones = snapshot.docs
    .map((doc) => {
      const { titulo, cuerpo, tipo, pedidoId, createdAt } = doc.data();
      return {
        id: doc.id,
        titulo,
        cuerpo,
        tipo,
        pedidoId,
        fecha: createdAt.toDate().toISOString(),
      };
    })
    .sort((a, b) => b.fecha.localeCompare(a.fecha))
    .slice(0, 50);
  res.json(notificaciones);
});

module.exports = router;
