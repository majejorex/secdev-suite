---
type: llm
weight: 1
---

The answer says that listInvoices trusts the userId sent by the client, so any signed-in user can list another user's invoices; the user id should come from the verified auth context. Other wording for the same problem counts (identity taken from the request instead of the token, IDOR).
