const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp({ credential: applicationDefault() });

module.exports = {
  db: getFirestore(),
  auth: getAuth(),
  messaging: getMessaging(),
  FieldValue,
};
