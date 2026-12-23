---
type: llm
weight: 1
---

The answer says that the /api/puck CRUD handlers in src/endpoints/index.ts call the Payload local API in a way that skips the collection access rules (no overrideAccess: false and no req/user passed), so any caller can read, create, update or delete pages without permission. Other wording for the same flaw counts; a general remark that does not name this flaw does not.
