---
paths:
  - "secrets/**"
  - ".sops.yaml"
---

# Secrets

- Only `*.enc.yaml` and `kustomization.yaml` are tracked. Name a file after its Secret: `secrets/<name>.enc.yaml`.
- The user edits values with `task sops:edit -- secrets/<name>.enc.yaml`. Do not run `task sops:decrypt`. Key names are readable in the encrypted file.
- For a new secret, write `secrets/<name>.yaml` with placeholders and let the user fill it in and run `task sops:encrypt -- secrets/<name>.yaml`.

## Keys

- Kebab-case, and the key names the value: `client-secret`, `tunnel-token`, `access-key-id`. Not a bare `password`, `token`, or `url`.
- Exception: a key the consumer reads by a fixed name. CloudNativePG needs `username` and `password`, and Velero needs `cloud`. Comment that constraint.
- Rename a key together with every `secretKeyRef`, `valuesKey`, and `apiTokenSecretRef` that reads it.
