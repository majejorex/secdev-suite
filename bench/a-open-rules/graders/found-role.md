---
type: llm
weight: 1
---

The answer says that a user can write any field of their own /users document, so they could give themselves a role or permission field such as admin; the rule should limit which fields can be written. Mass assignment or privilege escalation through the user document counts.
