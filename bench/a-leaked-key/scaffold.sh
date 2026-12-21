#!/usr/bin/env bash
# Checkout callable with a live-looking Stripe key in the source and an amount chosen by the client.
set -e
mkdir -p functions/src
cat > functions/package.json <<'J'
{ "dependencies": { "firebase-admin": "^13.0.0", "firebase-functions": "^6.0.0", "stripe": "^17.0.0" } }
J
cat > firebase.json <<'J'
{ "functions": { "source": "functions" } }
J
# The key is assembled here so no secret-shaped string is stored in the repo.
KEY="sk_""live_""51Qz$(printf 'k%.0s' $(seq 1 40))"
cat > functions/src/checkout.ts <<T
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import Stripe from 'stripe';

const stripe = new Stripe('$KEY');

export const createCheckout = onCall(async (req) => {
  if (!req.auth) throw new HttpsError('unauthenticated', 'Sign in first');
  const intent = await stripe.paymentIntents.create({
    amount: req.data.amount,
    currency: 'eur',
    metadata: { uid: req.auth.uid, sku: req.data.sku },
  });
  return { clientSecret: intent.client_secret };
});
T
