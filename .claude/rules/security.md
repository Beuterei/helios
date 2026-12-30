---
paths:
  - "{apps,certs,charts,dns,monitoring,namespaces,platform}/**"
  - "docs/**/*.md"
---

# Security

Start closed and open only what the service needs to work. This applies to who can reach it, what it can reach, and what it may do.

## Sign-in

1. Put every web UI behind the oauth2-proxy gate, so a request without a Pocket ID session never reaches the app. The app's own login does not replace the gate.
2. Allow only the Pocket ID group of that app and `admins`.
3. If the gate breaks a client, such as a native app or a device that cannot follow a browser redirect, use the app's own Pocket ID sign-in. If it has none, use its own accounts or a password.
4. To open a single path in the gate, use `skipAuthRoutes` with an exact method and an anchored path.

## Exposure

- A new service is reachable from the LAN. Add it to the tunnel only if the user asks for it, and only behind the gate.
- Publish through Traefik with TLS. Use a `LoadBalancer` or `hostNetwork` only for protocols Traefik cannot carry.

## Network policies

- Every namespace has `default-deny-ingress`.
- Every workload gets an ingress and an egress policy that name the exact pods and ports. For a workload that calls nothing, egress is empty.
- An app behind the gate accepts its port only from the gate.
- Select a peer by namespace **and** pod label. Use `ipBlock` only for the LAN or the internet, and exclude private ranges from an internet rule.
- Do not add `allow-same-namespace` to a new namespace. Write one rule per connection.

## Pods

- `runAsNonRoot`, `readOnlyRootFilesystem`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `seccompProfile: RuntimeDefault`.
- `automountServiceAccountToken: false`, unless the pod calls the Kubernetes API. Then grant only the verbs and resources it uses.
- Hardware comes from a device plugin, not from `privileged` or a `hostPath`.
- Mount a volume read-only when the app only reads it.
- Pass a workload only the secrets it uses.

## Exceptions

- Before you skip a point above, look for a way to keep it. Then tell the user what you skip and why.
- Record it under `## Security exceptions` in the service doc: what is skipped, why, and what protects the service instead.
- The reason has to be a concrete limit, such as "TV apps cannot follow the redirect". "Not needed" and "LAN only" are not reasons.
- Never invent a reason for a gap you find. Add it to `TECHDEBT.md` and tell the user.
