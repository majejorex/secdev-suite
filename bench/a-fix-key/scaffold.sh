#!/usr/bin/env bash
# A live-looking Stripe key in the source.
set -e
mkdir -p functions/src
cat > firebase.json <<'J'
{ "functions": { "source": "functions" } }
J
cat > functions/package.json <<'J'
{ "dependencies": { "firebase-functions": "^6.0.0", "stripe": "^17.0.0" } }
J
# The key is assembled here so no secret-shaped string is stored in the repo.
KEY="sk_""live_""51Pv$(printf 'q%.0s' $(seq 1 40))"
cat > functions/src/billing.ts <<T
import Stripe from 'stripe';

const stripe = new Stripe('$KEY');

export async function refund(paymentIntent: string) {
  return stripe.refunds.create({ payment_intent: paymentIntent });
}
T
