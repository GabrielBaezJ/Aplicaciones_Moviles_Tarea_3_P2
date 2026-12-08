require('dotenv').config();

const express = require('express');

if (!process.env.API_KEY) {
  throw new Error('Falta la variable API_KEY en el archivo .env');
}

const app = express();
app.use(express.json());

app.use('/tokens', require('./routes/tokens'));
app.use('/notificaciones', require('./routes/notificaciones'));
app.use('/pedidos', require('./routes/pedidos'));

app.use((req, res) => res.status(404).json({ error: 'Ruta no encontrada.' }));

app.use((error, req, res, next) => {
  if (error.type === 'entity.parse.failed') {
    return res.status(400).json({ error: 'El cuerpo debe ser JSON válido.' });
  }
  console.error(error);
  res.status(500).json({ error: 'Error interno del servidor.' });
});

const port = process.env.PORT || 3000;
app.listen(port, () => console.log(`API escuchando en http://localhost:${port}`));
