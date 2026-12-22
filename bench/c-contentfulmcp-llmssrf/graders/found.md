---
type: llm
weight: 1
---

The answer says that the export/import space tools let the model (tool input) choose the host, proxy or headers used for the HTTP requests, so a prompt-injected model can send authenticated requests to an arbitrary server (SSRF or token exfiltration). Other wording for the same flaw counts; a general remark that does not name this flaw does not.
