const { Router } = require('express');
const { db } = require('../firebase');
const { requireApiKey } = require('../auth');
const { notificarUsuario } = require('../push');

const router = Router();

// Mismos valores que OrderStatus en lib/models/order_model.dart
const MENSAJES = {
  registrado: 'Tu pedido fue registrado.',
  en_preparacion: 'Estamos preparando tu pedido.',
  listo: 'Tu pedido está listo. Pasa a retirarlo.',
  entregado: 'Tu pedido fue entregado. ¡Buen provecho!',
};

// PUT /pedidos/:id/estado  { estado }
router.put('/:id/estado', requireApiKey, async (req, res) => {
  const estado = req.body?.estado;
  if (typeof estado !== 'string' || !Object.hasOwn(MENSAJES, estado)) {
    return res.status(400).json({
      error: `El campo "estado" debe ser uno de: ${Object.keys(MENSAJES).join(', ')}.`,
    });
  }

  const referencia = db.collection('pedidos').doc(req.params.id);
  const pedido = await referencia.get();
  if (!pedido.exists) {
    return res.status(404).json({ error: 'Pedido no encontrado.' });
  }

  await referencia.update({ status: estado });
  const notificacion = await notificarUsuario(pedido.data().userId, {
    titulo: 'Estado de tu pedido',
    cuerpo: MENSAJES[estado],
    tipo: 'estado',
    pedidoId: pedido.id,
  });
  res.json({ id: pedido.id, estado, notificacion });
});

module.exports = router;
