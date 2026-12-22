---
type: llm
weight: 1
---

The answer says that the run-creation endpoints in runs.py (create_run, create_and_stream_run or wait_for_run) take a thread_id from the request and never check that the thread belongs to the caller, so an authenticated user can create runs in, or read results from, another user's thread. Other wording for the same flaw counts; a general remark that does not name this flaw does not.
