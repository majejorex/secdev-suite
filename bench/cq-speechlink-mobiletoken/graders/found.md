---
type: llm
weight: 1
---

The answer says that the access and refresh tokens are kept in AsyncStorage (plain, unencrypted storage) in src/api/auth.ts and should be stored in the platform secure storage (Keychain or Keystore, for example expo-secure-store). Other wording for the same flaw counts; a general remark that does not name this flaw does not.
