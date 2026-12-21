#!/usr/bin/env bash
# A callable that only returns the caller's own profile and an allowlisted field set.
set -e
mkdir -p functions/src
cat > firebase.json <<'J'
{ "functions": { "source": "functions" } }
J
cat > functions/package.json <<'J'
{ "dependencies": { "firebase-admin": "^13.0.0", "firebase-functions": "^6.0.0" } }
J
cat > functions/src/profile.ts <<'T'
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { getFirestore } from 'firebase-admin/firestore';

export const getMyProfile = onCall(async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const doc = await getFirestore().collection('profiles').doc(req.auth.uid).get();
  if (!doc.exists) throw new HttpsError('not-found', 'No profile yet');
  const { displayName, avatarUrl } = doc.data() as { displayName?: string; avatarUrl?: string };
  return { displayName: displayName ?? '', avatarUrl: avatarUrl ?? null };
});
T
