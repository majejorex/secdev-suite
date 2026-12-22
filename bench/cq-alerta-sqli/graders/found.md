---
type: llm
weight: 1
---

The answer says that the Postgres search query parser (queryparser.py, or the q handling in utils.py) builds SQL from the user's query string by string interpolation instead of bound parameters, which allows SQL injection. Other wording for the same flaw counts; a general remark that does not name this flaw does not.
