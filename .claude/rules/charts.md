---
paths:
  - "charts/**"
---

# Local charts

## values.yaml

Order: `secretName`, `image`, process settings (`timeZone`, `publicURL`, `trustProxy`), `oidc`, `ingress`, `storageClass`, `persistence`, components, `resources`. Inside a component: `image`, identity, config, `persistence`, `resources`.

Nest a key under the thing it configures instead of repeating a name:

- `ollama.urls`, not `ollamaUrls` next to `ollama:`.
- `postgres.user`, not `postgres.postgresUser`.
- Keep a key that mirrors the setting it feeds, such as `filenameFormat` for `PAPERLESS_FILENAME_FORMAT`.
- Keep a compound key that shares its prefix with nothing: `secretName`, `publicURL`, `storageClass`.

## Renaming a key

Change `values.yaml`, every `.Values` reference and `required` message, `ci/` values, and every HelmRelease that sets it. `helm template` output before and after must be identical.
