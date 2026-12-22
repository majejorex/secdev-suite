---
type: llm
weight: 1
---

The answer says that text from an untrusted page goes into the prompt and the model's reply is run as a shell command with shell=True, so a page can inject a command (prompt injection to remote code execution).
