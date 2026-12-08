const { db, messaging, FieldValue } = require('./firebase');

const TOKEN_INVALIDO = [
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
];

// Guarda la notificación en el historial y la envía a los dispositivos del usuario.
async function notificarUsuario(userId, { titulo, cuerpo, tipo, pedidoId }) {
  const notificacion = await db.collection('notificaciones').add({
    userId,
    titulo,
    cuerpo,
    tipo,
    pedidoId,
    createdAt: FieldValue.serverTimestamp(),
  });

  const snapshot = await db.collection('tokens').where('userId', '==', userId).get();
  const tokens = snapshot.docs.map((doc) => doc.id);
  if (tokens.length === 0) return { id: notificacion.id, enviados: 0 };

  const resultado = await messaging.sendEachForMulticast({
    tokens,
    notification: { title: titulo, body: cuerpo },
    data: { tipo, pedidoId, notificacionId: notificacion.id },
    android: { priority: 'high', notification: { channelId: 'pedidos' } },
  });

  const caducados = tokens.filter((_, i) =>
    TOKEN_INVALIDO.includes(resultado.responses[i].error?.code),
  );
  await Promise.all(caducados.map((token) => db.collection('tokens').doc(token).delete()));

  return { id: notificacion.id, enviados: resultado.successCount };
}

module.exports = { notificarUsuario };
