# blocky

DNS and ad blocking for the LAN and the cluster.

It also answers the `luisbeu.de` names with this node's address.

## Overview

|               |                                                   |
| ------------- | ------------------------------------------------- |
| URL           | None. DNS on port 53 of the node                  |
| Access        | LAN and cluster                                   |
| Sign-in       | None                                              |
| Namespace     | `network`                                         |
| Deployed by   | `dns/blocky.yaml`, `platform/coredns-custom.yaml` |
| Depends on    | A DHCP reservation for this node on the gateway   |
| Data          | None. Blocklists are downloaded at start          |
| Backup        | None needed                                       |
| Upstream docs | [Blocky]                                          |

## Setup

1. On the gateway, reserve the node address that `mapping` in `dns/blocky.yaml` uses.
2. Keep LAN DHCP DNS on the gateway or a public resolver until Blocky runs. The node uses the same DNS, so pointing it at Blocky too early means it cannot pull images.
3. Once HelmRelease `blocky` is Ready, set LAN DHCP DNS to the node address.
4. Check: this prints the node address.

   ```sh
   ip=$(kubectl -n network get svc blocky -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
   nix shell nixpkgs#dig -c dig +short @"$ip" auth.luisbeu.de
   ```

## Operations

**Blocky is down and pods cannot resolve names.** Send CoreDNS back to the host resolver:

```sh
flux suspend kustomization platform
kubectl -n kube-system delete configmap coredns-custom
kubectl -n kube-system rollout restart deploy/coredns
```

If the host resolver is Blocky as well, also give the host another DNS server.

See [the README](../README.md#1-prepare).

When Blocky is back, run `flux resume kustomization platform`.

## Gotchas

- A new host name goes into both `mapping` and `allowedDomains`.

[Blocky]: https://0xerr0r.github.io/blocky/latest/
