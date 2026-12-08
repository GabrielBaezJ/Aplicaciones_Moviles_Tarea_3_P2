# API Cafetería

API REST (Node.js + Express + firebase-admin) que envía las notificaciones push de la app.

## Puesta en marcha

1. En Firebase Console > Configuración del proyecto > Cuentas de servicio, generar una clave privada y guardarla como `api/serviceAccountKey.json`.
2. Copiar `.env.example` a `.env` y cambiar `API_KEY`.
3. Instalar y ejecutar:

```bash
npm install
npm start
```

La app usa `http://10.0.2.2:3000` (emulador Android). En un dispositivo físico:

```bash
flutter run --dart-define=API_URL=http://<IP-de-la-PC>:3000
```

## Endpoints

| Método | Ruta | Autenticación | Cuerpo | Descripción |
| --- | --- | --- | --- | --- |
| POST | `/tokens` | `Authorization: Bearer <ID token>` | `{ "token": "<token FCM>" }` | Registra el token FCM del dispositivo. |
| POST | `/notificaciones/compra` | `Authorization: Bearer <ID token>` | `{ "pedidoId": "..." }` | Envía el push de compra confirmada. |
| GET | `/notificaciones` | `Authorization: Bearer <ID token>` | — | Historial de notificaciones del usuario. |
| PUT | `/pedidos/:id/estado` | `x-api-key: <API_KEY>` | `{ "estado": "listo" }` | Cambia el estado del pedido y notifica al cliente. |

Estados válidos: `registrado`, `en_preparacion`, `listo`, `entregado`.

Ejemplo:

```bash
curl -X PUT http://localhost:3000/pedidos/<id>/estado \
  -H "Content-Type: application/json" \
  -H "x-api-key: cambia-esta-clave" \
  -d '{"estado":"listo"}'
```

## Colecciones de Firestore

- `tokens/{tokenFCM}`: `userId`, `updatedAt`
- `notificaciones/{id}`: `userId`, `titulo`, `cuerpo`, `tipo`, `pedidoId`, `createdAt`
