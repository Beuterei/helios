---
paths:
  - "renovate.json"
  - "{apps,dns,platform,sources}/**/*.yaml"
  - "charts/*/values.yaml"
---

# Renovate

Change `renovate.json` in the same edit that adds, removes, or repins a dependency.

- **New manifest directory** with a HelmRelease, OCIRepository, or GitRepository: add it to `flux.managerFilePatterns`.
- **New release of a local chart:** add its file to the rule that disables `HelmChart` updates.
- **Automerge** covers image patches and digests of listed packages only. Add a package only if reverting the tag fully rolls it back, and it does not migrate data, terminate TLS, resolve DNS, back up volumes, or run as a device plugin.
- **Everything else** stays a review PR. It needs no `automerge: false` rule, because automerge is off by default.
- **Intentional pin:** `matchDatasources: ["docker"]`, `enabled: false`, and a `description` that says why.
- **Image tags** are exact. Do not set `pinDigests`.
- **Removed manifest:** delete its `matchFileNames` or `matchPackageNames` entry.
