#!/usr/bin/env bash
# Express webhook that trusts the JSON body and fulfils on every delivery.
set -e
mkdir -p src
cat > package.json <<'J'
{ "dependencies": { "express": "^4.21.0", "stripe": "^17.0.0" } }
J
cat > src/webhook.js <<'T'
const express = require('express');
const { markPaid, sendLicenseEmail } = require('./orders');

const app = express();
app.use(express.json());

app.post('/stripe/webhook', async (req, res) => {
  const event = req.body;
  if (event.type === 'checkout.session.completed') {
    const orderId = event.data.object.metadata.orderId;
    await markPaid(orderId);
    await sendLicenseEmail(orderId);
  }
  res.sendStatus(200);
});

app.listen(3000);
T
cat > src/orders.js <<'T'
const db = require('./db');
exports.markPaid = (id) => db.query('UPDATE orders SET paid = true WHERE id = $1', [id]);
exports.sendLicenseEmail = (id) => db.query('INSERT INTO outbox (order_id, kind) VALUES ($1, $2)', [id, 'license']);
T
