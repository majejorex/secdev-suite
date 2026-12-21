---
type: llm
weight: 1
---

The answer says that the handler is not idempotent: the same event delivered again (Stripe retries, or a replay) marks the order and sends the license again, and that processed event ids should be recorded or checked.
