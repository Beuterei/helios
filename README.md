# Helios

Flux GitOps for the single-node k3s cluster `helios`.

Everything on the cluster comes from this repo.

The host itself is configured in [nixos-config](https://github.com/Beuterei/nixos-config).

- [Services](#services): what runs here
- [Operate](#operate): daily commands
- [Secrets](#secrets): edit and create them
- [Layout](#layout): where a manifest goes
- [Rebuild from zero](#rebuild-from-zero): empty server to working cluster

## Services

| Service                                          | Used for                        |
| ------------------------------------------------ | ------------------------------- |
| **Apps**                                         |                                 |
| [bentopdf](docs/bentopdf.md)                     | PDF tools                       |
| [grafana](docs/grafana.md)                       | Dashboards                      |
| [home-assistant](docs/home-assistant.md)         | Smart home                      |
| [isponsorblocktv](docs/isponsorblocktv.md)       | Skips sponsors on the TV        |
| [jellyfin](docs/jellyfin.md)                     | Media server                    |
| [norish](docs/norish.md)                         | Recipes                         |
| [ollama](docs/ollama.md)                         | Local language models           |
| [open-webui](docs/open-webui.md)                 | Chat with the local models      |
| [paperless](docs/paperless.md)                   | Document archive                |
| **Access**                                       |                                 |
| [blocky](docs/blocky.md)                         | DNS and ad blocking             |
| [cert-manager](docs/cert-manager.md)             | TLS certificate                 |
| [cloudflared](docs/cloudflared.md)               | Internet access                 |
| [oauth2-proxy](docs/oauth2-proxy.md)             | Sign-in gate in front of apps   |
| [pocket-id](docs/pocket-id.md)                   | Single sign-on                  |
| **Platform**                                     |                                 |
| [cloudnative-pg](docs/cloudnative-pg.md)         | Postgres and its backups        |
| [generic-cdi-plugin](docs/generic-cdi-plugin.md) | GPU and Zigbee stick for pods   |
| [local-path-raid](docs/local-path-raid.md)       | Volumes on the ZFS pool         |
| [monitoring](docs/monitoring.md)                 | Metrics and alerts              |
| [reloader](docs/reloader.md)                     | Restarts pods on secret changes |
| [velero](docs/velero.md)                         | File backups                    |

```mermaid
flowchart LR
  lan[LAN client] -->|DNS from Blocky| traefik[Traefik]
  inet[Internet client] --> cf[Cloudflare] --> cloudflared[cloudflared]
  traefik --> gate[oauth2-proxy]
  cloudflared --> gate
  gate --> app[App]
  gate -.->|sign-in| pocket[Pocket ID]
  traefik -->|exceptions| app
```

## Operate

Flux applies every push to `main`. Run tasks from this directory:

```sh
task build        # render everything to catch mistakes before a push
task diff         # working tree against the cluster
task reconcile    # apply the pushed commit now
task status       # state of all layers and releases
task backup:restore -- <namespace>    # see docs/velero.md
```

## Secrets

Secrets are encrypted with SOPS to the age key in `.sops.yaml`.

Editing needs the private key in `~/.config/sops/age/keys.txt`.

```sh
task sops:edit -- secrets/<name>.enc.yaml       # change a value
task sops:encrypt -- secrets/<name>.yaml        # encrypt a new file and delete the plaintext
task sops:decrypt -- secrets/<name>.enc.yaml    # print it
```

List a new file in `secrets/kustomization.yaml`.

### Create an age key

1. Generate a post-quantum key. This prints the public key and does not overwrite an existing file.

   ```sh
   mkdir -p ~/.config/sops/age
   nix shell nixpkgs#age -c age-keygen -pq -o ~/.config/sops/age/keys.txt
   ```

2. Put the public key in `.sops.yaml`, here and in `nixos-config`.
3. Store the private key outside this server, for example in a password manager.

## Layout

One directory holds one kind of object. Each layer is a Flux Kustomization in `clusters/helios`.

| Path                      | Holds                                                              | Layer              | Waits for                                                     |
| ------------------------- | ------------------------------------------------------------------ | ------------------ | ------------------------------------------------------------- |
| `clusters/helios`         | Flux `Kustomization`. `flux-system/` is generated                  | `flux-system`      |                                                               |
| `namespaces`              | `Namespace`, `PriorityClass`                                       | `namespaces`       |                                                               |
| `sources`                 | `HelmRepository`, `OCIRepository`, `GitRepository`                 | `sources`          |                                                               |
| `dns`                     | `HelmRelease` for Blocky                                           | `dns`              | namespaces, sources                                           |
| `platform`                | `HelmRelease`, CoreDNS `ConfigMap`                                 | `platform`         | dns                                                           |
| `platform/cert-manager`   | `HelmRelease`                                                      | `cert-manager`     | namespaces, sources                                           |
| `platform/cloudnative-pg` | `HelmRelease`                                                      | `cloudnative-pg`   | namespaces, sources, cert-manager                             |
| `secrets`                 | Encrypted `Secret`                                                 | `secrets`          | namespaces                                                    |
| `certs`                   | `ClusterIssuer`, `Certificate`                                     | `certs`            | namespaces, cert-manager, secrets                             |
| `apps`                    | `HelmRelease`, `NetworkPolicy`                                     | `apps`             | platform, certs, secrets, cloudnative-pg, namespaces, sources |
| `platform/cloudflared`    | `HelmRelease`, `NetworkPolicy`                                     | `cloudflared`      | namespaces, sources, secrets                                  |
| `platform/velero`         | `HelmRelease`                                                      | `backups`          | namespaces, secrets                                           |
| `platform/monitoring`     | `HelmRelease`                                                      | `monitoring-stack` | namespaces, sources, secrets                                  |
| `monitoring`              | Grafana objects, `PrometheusRule`, `ScrapeConfig`, `NetworkPolicy` | `monitoring`       | monitoring-stack, certs, secrets                              |

`charts` holds the local Helm charts.

A release in `apps` or `platform` installs them.

`platform` itself holds the node plugins, Reflector, Reloader, and the CoreDNS override.

A `NetworkPolicy` in `apps` is only for upstream charts, because local charts bring their own.

## Rebuild from zero

For an empty server with no data and no backup. The encrypted secrets in git are reused.

### 1. Prepare

You need these from outside the server:

- The age private key
- The SSH key for GitHub, and a GitHub token that may administer this repo
- Admin access to the gateway, and to Cloudflare, Hetzner, healthchecks.io, and Telegram if something there is gone too

Then do two things **before** you install:

1. On the gateway, reserve the node address from `mapping` in `dns/blocky.yaml`, and set LAN DHCP DNS to the gateway or a public resolver. It normally points at Blocky on this server, so nothing on the LAN can resolve names while the server is gone.
2. In Hetzner bucket `backup-lb`, move the old `cnpg/<app>/` folders away. New databases [refuse to archive](docs/cloudnative-pg.md#setup) into them.

### 2. Host

Install NixOS from [nixos-config](https://github.com/Beuterei/nixos-config), including the ZFS pool.

Continue when `kubectl get nodes` shows the node Ready.

### 3. Flux

```sh
export GITHUB_TOKEN=<token>
flux bootstrap github \
  --owner=Beuterei \
  --repository=helios \
  --branch=main \
  --path=clusters/helios \
  --personal

kubectl -n flux-system create secret generic sops-age \
  --from-file=pq.agekey="$HOME/.config/sops/age/keys.txt"

task reconcile
task status
```

The key name has to end in `.agekey`. Repeat `task status` until every layer is Ready.

### 4. Services

Follow the Setup section of each doc, in this order:

1. [Pocket ID]
2. [Blocky]
3. [Paperless], [Open WebUI], [Norish]
4. [Jellyfin]
5. [Home Assistant]
6. [CloudNativePG], [Velero], [Monitoring]

[cloudflared](docs/cloudflared.md#setup), [cert-manager](docs/cert-manager.md#setup), and [isponsorblocktv](docs/isponsorblocktv.md#setup) need work only if their token or ID is gone.

The rest needs nothing.

If you do have backups, restore the [databases](docs/cloudnative-pg.md#operations) and [files](docs/velero.md#operations) before the first sign-in.

In that case, leave the `cnpg/` folders where they are.

[Pocket ID]: docs/pocket-id.md#setup
[Blocky]: docs/blocky.md#setup
[Paperless]: docs/paperless.md#setup
[Open WebUI]: docs/open-webui.md#setup
[Norish]: docs/norish.md#setup
[Jellyfin]: docs/jellyfin.md#setup
[Home Assistant]: docs/home-assistant.md#setup
[CloudNativePG]: docs/cloudnative-pg.md#setup
[Velero]: docs/velero.md#setup
[Monitoring]: docs/monitoring.md#setup
