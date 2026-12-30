---
paths:
  - "{apps,certs,clusters,dns,monitoring,namespaces,platform,sources}/**/*.{yaml,yml}"
---

# Manifests and Flux layers

The Layout table in `README.md` says which kinds each directory may hold and which layers it waits for. Put a manifest where its kind belongs, not beside the feature it supports.

- `Namespace` goes in `namespaces/`, a chart source in `sources/`, a `Secret` in `secrets/`. Never beside the HelmRelease.
- A release that needs a namespace, chart source, TLS secret, or SOPS secret gets it through `dependsOn` on that Flux layer. Do not copy the object.
- Flux Kustomizations in `clusters/helios/` keep `prune: true` and `wait: true`.
- `namespaces/` and `sources/` set `kustomize.toolkit.fluxcd.io/prune: disabled` in their `kustomization.yaml`, so moving a layer cannot delete a live namespace or chart source. Keep it.
- `force: true` is only for taking ownership during a move. Remove it afterwards.

## Facts that hold everywhere

- Local charts in `charts/` are installed from the `flux-system` GitRepository with `reconcileStrategy: Revision`. Their chart version never changes, so `ChartVersion` would keep the first package.
- App namespaces and `monitoring` have a `default-deny-ingress` NetworkPolicy. A new caller needs its own allow rule.
- The wildcard TLS secret is issued in `cert-manager`. Reflector copies it to the namespaces named in `certs/certificate.yaml`.
- Open WebUI, Paperless, and Norish are published by the oauth2-proxy release in their namespace, not by an Ingress of their own.
- Velero backs up every claim in an included namespace. Label a claim `helios.luisbeu.de/backup: skip` when its content can be rebuilt.
