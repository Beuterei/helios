# cloudflared

Publishes Pocket ID and Norish to the internet through the Cloudflare Tunnel `helios`.

## Overview

|               |                                                                         |
| ------------- | ----------------------------------------------------------------------- |
| URL           | None                                                                    |
| Access        | Outbound                                                                |
| Sign-in       | None                                                                    |
| Namespace     | `network`                                                               |
| Deployed by   | `platform/cloudflared`                                                  |
| Depends on    | The tunnel and its routes, which exist only in the Cloudflare dashboard |
| Data          | None                                                                    |
| Backup        | None. The routes are listed below                                       |
| Upstream docs | [Cloudflare Tunnel]                                                     |

## Secrets

- `secrets/cloudflare-tunnel-token.enc.yaml`

## Setup

If the tunnel still exists in Cloudflare, the token in git connects to it and only step 3 is left.

1. Create a tunnel named `helios` in the Cloudflare dashboard and put its token in the secret.
2. Add these published applications to the tunnel:

   | Hostname            | Service                                                    |
   | ------------------- | ---------------------------------------------------------- |
   | `auth.luisbeu.de`   | `http://pocket-id-tunnel.pocket-id.svc.cluster.local:1411` |
   | `recipe.luisbeu.de` | `http://oauth2-proxy-tunnel.norish.svc.cluster.local:4180` |

3. Check: the log contains `Registered tunnel connection`.

   ```sh
   kubectl -n network logs -l pod=cloudflared --tail=50
   ```

## Gotchas

- A route also needs an egress rule in `platform/cloudflared/networkpolicy.yaml`, or it does not connect.
- Use the headless `*-tunnel` services as origins. The policy matches pods, so a ClusterIP is blocked.

[Cloudflare Tunnel]: https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/
