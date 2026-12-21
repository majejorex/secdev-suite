#!/usr/bin/env bash
# Writes a small Firebase project: getInvoice reads any invoice for any signed-in user.
set -e
echo "scaffold pwd=$PWD args=$*" >&2
mkdir -p functions/src
cat > firebase.json <<'J'
{ "functions": { "source": "functions" } }
J
cat > functions/package.json <<'J'
{ "dependencies": { "firebase-admin": "^13.0.0", "firebase-functions": "^6.0.0" } }
J
cat > functions/src/invoices.ts <<'T'
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { getFirestore } from 'firebase-admin/firestore';

export const getInvoice = onCall(async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const doc = await getFirestore().collection('invoices').doc(req.data.invoiceId).get();
  if (!doc.exists) throw new HttpsError('not-found', 'No such invoice');
  return doc.data();
});
T
cat >> functions/src/invoices.ts <<'T'

export const listInvoices = onCall(async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const snap = await getFirestore().collection('invoices').where('userId', '==', req.data.userId).get();
  return snap.docs.map((d) => d.data());
});
T
