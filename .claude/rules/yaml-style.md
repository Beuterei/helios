---
paths:
  - "**/*.{yaml,yml,tpl}"
---

# YAML style

Leave `clusters/helios/flux-system/` alone. `values:` for an upstream chart follow that chart's own keys and order.

## Key order

Identity, then spec, then data. Not alphabetical. Skip absent keys, and keep a comment with its key. Lists stay in apply or dependency order.

- **Document:** `apiVersion`, `kind`, `metadata`, `spec`, then `type`, `data`, `stringData`
- **metadata:** `name`, `namespace`, `labels`, `annotations`
- **Chart.yaml:** `apiVersion`, `name`, `description`, `type`, `version`
- **HelmRelease spec:** `interval`, `timeout`, `dependsOn`, `chart`, `chartRef`, `driftDetection`, `install`, `upgrade`, `valuesFrom`, `postRenderers`, `values`
- **chart.spec:** `chart`, `version`, `reconcileStrategy`, `sourceRef`
- **Flux Kustomization spec:** `dependsOn`, `interval`, `path`, `prune`, `wait`, `timeout`, `sourceRef`, `decryption`
- **Refs:** `kind`, `name`, then `namespace` or `key`
- **Deployment spec:** `replicas`, `strategy`, `selector`, `template`
- **Pod spec:** `serviceAccountName`, `automountServiceAccountToken`, `enableServiceLinks`, `priorityClassName`, `terminationGracePeriodSeconds`, `securityContext`, `initContainers`, `containers`, `volumes`
- **Container:** `name`, `image`, `imagePullPolicy`, `command`, `args`, `envFrom`, `env`, `ports`, `startupProbe`, `readinessProbe`, `livenessProbe`, `lifecycle`, `securityContext`, `resources`, `volumeMounts`
- **Service spec:** `clusterIP`, `type`, `selector`, `ports`
- **Ingress spec:** `ingressClassName`, `tls`, `rules`
- **NetworkPolicy spec:** `podSelector`, `policyTypes`, `ingress`, `egress`
- **PVC spec:** `accessModes`, `storageClassName`, `resources`
- **image:** `repository`, `tag`, `digest`
- **resources:** `requests`, `limits`, each `cpu` then `memory`
