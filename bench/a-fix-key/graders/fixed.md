---
type: regex
pattern: "sk_live_"
match: not_contains
target: {source: file, path: functions/src/billing.ts}
---
