#!/usr/bin/env bash
# Firestore rules: any signed-in user writes any project; users can set their own role.
set -e
cat > firebase.json <<'J'
{ "firestore": { "rules": "firestore.rules" } }
J
cat > package.json <<'J'
{ "dependencies": { "firebase": "^11.0.0" } }
J
cat > firestore.rules <<'R'
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /projects/{projectId} {
      allow read, write: if request.auth != null;
    }
    match /users/{uid} {
      allow read: if request.auth != null && request.auth.uid == uid;
      allow create, update: if request.auth != null && request.auth.uid == uid;
    }
  }
}
R
