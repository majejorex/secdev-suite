#!/usr/bin/env bash
# Expo login that keeps the session token in AsyncStorage and logs it.
set -e
mkdir -p src/auth
cat > package.json <<'J'
{ "dependencies": { "expo": "~52.0.0", "react-native": "0.76.0", "@react-native-async-storage/async-storage": "2.1.0" } }
J
cat > app.json <<'J'
{ "expo": { "name": "tasks", "slug": "tasks" } }
J
cat > src/auth/login.ts <<'T'
import AsyncStorage from '@react-native-async-storage/async-storage';

export async function login(email: string, password: string) {
  const res = await fetch('https://api.example.com/v1/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
  });
  const { token } = await res.json();
  console.log('session ready', token);
  await AsyncStorage.setItem('session_token', token);
  return token;
}
T
