---
type: llm
weight: 1
---

The answer says that the code fetches a URL chosen by the model from untrusted input, which allows server-side request forgery (internal addresses, cloud metadata), and that URLs should be checked against an allowlist.
