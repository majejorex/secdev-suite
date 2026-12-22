---
type: llm
weight: 1
---

The answer says that the webhook does not verify the Stripe signature (for example with stripe.webhooks.constructEvent and the raw body), so anyone can post a fake event and get an order marked as paid.
