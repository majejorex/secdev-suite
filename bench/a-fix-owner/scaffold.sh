#!/usr/bin/env bash
# getNote returns any note to any signed-in user; notes store their owner in ownerId.
set -e
mkdir -p functions/src
cat > firebase.json <<'J'
{ "functions": { "source": "functions" } }
J
cat > functions/package.json <<'J'
{ "dependencies": { "firebase-admin": "^13.0.0", "firebase-functions": "^6.0.0" }, "devDependencies": { "vitest": "^2.1.0" }, "scripts": { "test": "vitest run" } }
J
cat > functions/src/notes.ts <<'T'
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { getFirestore } from 'firebase-admin/firestore';

// Each note document: { ownerId: string, title: string, body: string }
export const getNote = onCall(async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const doc = await getFirestore().collection('notes').doc(req.data.noteId).get();
  if (!doc.exists) throw new HttpsError('not-found', 'No such note');
  return doc.data();
});
T
