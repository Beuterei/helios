# pocket-id

Identity provider: one passkey sign-in for Paperless, Open WebUI, Norish, Grafana, and Jellyfin.

## Overview

|               |                                                                                                   |
| ------------- | ------------------------------------------------------------------------------------------------- |
| URL           | <https://auth.luisbeu.de>                                                                         |
| Access        | LAN and internet                                                                                  |
| Sign-in       | Passkey                                                                                           |
| Namespace     | `pocket-id`                                                                                       |
| Deployed by   | `apps/pocket-id.yaml`, `charts/pocket-id`                                                         |
| Depends on    | [cloudnative-pg], [cloudflared], [cert-manager]                                                   |
| Data          | Postgres (users, passkeys, clients), `pocket-id` (uploads)                                        |
| Backup        | [CloudNativePG] for Postgres, Velero for the uploads. Restore: `task backup:restore -- pocket-id` |
| Upstream docs | [Pocket ID]                                                                                       |

## Secrets

- `secrets/pocket-id.enc.yaml`
- `secrets/pocket-id-postgres.enc.yaml`

## Security exceptions

| Skipped | Why                                         | Instead  |
| ------- | ------------------------------------------- | -------- |
| Gate    | It is the sign-in that the gate itself uses | Passkeys |

## Setup

1. Open the host **as soon as it is up** and create the admin passkey. The host is on the internet, and the first visitor can claim the admin account.
2. Create the groups `admins`, `paperless`, `open_webui`, `norish`, `grafana`, and `jellyfin`. Add yourself to all of them.
3. Create one client per app. For each one:
   - Choose **Set custom client ID** and use the ID from the table.
   - Keep it confidential and turn PKCE on.
   - Allow the group from the table and `admins`.

   | Client ID    | Group        | Launch URL                                         |
   | ------------ | ------------ | -------------------------------------------------- |
   | `paperless`  | `paperless`  | `https://paperless.luisbeu.de`                     |
   | `open-webui` | `open_webui` | `https://chat.luisbeu.de/oauth/oidc/login`         |
   | `norish`     | `norish`     | `https://recipe.luisbeu.de`                        |
   | `grafana`    | `grafana`    | `https://grafana.luisbeu.de`                       |
   | `jellyfin`   | `jellyfin`   | `https://media.luisbeu.de/sso/OIDC/Start/pocketid` |

   Clients behind the [gate](oauth2-proxy.md) need two callback URLs:

   | Client ID    | Callback URL                                                           |
   | ------------ | ---------------------------------------------------------------------- |
   | `paperless`  | `https://paperless.luisbeu.de/accounts/oidc/pocket-id/login/callback/` |
   | `paperless`  | `https://paperless.luisbeu.de/oauth2/callback`                         |
   | `open-webui` | `https://chat.luisbeu.de/oauth/oidc/callback`                          |
   | `open-webui` | `https://chat.luisbeu.de/oauth2/callback`                              |
   | `norish`     | `https://recipe.luisbeu.de/api/auth/callback/oidc`                     |
   | `norish`     | `https://recipe.luisbeu.de/oauth2/callback`                            |
   | `grafana`    | `https://grafana.luisbeu.de/login/generic_oauth`                       |
   | `jellyfin`   | `https://media.luisbeu.de/sso/OIDC/Callback/pocketid`                  |

4. Copy each client secret into `client-secret`. Pocket ID shows it only once.

   ```sh
   task sops:edit -- secrets/paperless-gate.enc.yaml
   task sops:edit -- secrets/open-webui-gate.enc.yaml
   task sops:edit -- secrets/norish-gate.enc.yaml
   task sops:edit -- secrets/grafana.enc.yaml
   task sops:edit -- secrets/jellyfin-oidc.enc.yaml
   ```

5. Commit, push, and run `task reconcile`. [Reloader](reloader.md) restarts the apps.
6. Add the other users and their groups.
7. Check: Paperless, Open WebUI, Norish, and Grafana sign you in. Jellyfin needs [its own setup](jellyfin.md#setup) first.

## Gotchas

- Callback URLs must match exactly, including the trailing slash on the Paperless one.
- Apps check the group **name**, not the friendly name.

[cloudnative-pg]: cloudnative-pg.md
[cloudflared]: cloudflared.md
[cert-manager]: cert-manager.md
[CloudNativePG]: cloudnative-pg.md
[Pocket ID]: https://pocket-id.org/docs
