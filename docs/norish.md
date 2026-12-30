# norish

Recipes, meal plan, and grocery list.

## Overview

|               |                                                                                                |
| ------------- | ---------------------------------------------------------------------------------------------- |
| URL           | <https://recipe.luisbeu.de>                                                                    |
| Access        | LAN and internet                                                                               |
| Sign-in       | Pocket ID through the [gate]: `norish`, or `admins` as admin                                   |
| Namespace     | `norish`                                                                                       |
| Deployed by   | `apps/norish.yaml`, `charts/norish`, `apps/oauth2-proxy-norish.yaml`                           |
| Depends on    | [pocket-id], [oauth2-proxy], [cloudnative-pg], [ollama], [cloudflared], [cert-manager]         |
| Data          | `norish-uploads` (recipe files), Postgres, `norish-valkey` (queue)                             |
| Backup        | Velero for the uploads, [CloudNativePG] for Postgres. Restore: `task backup:restore -- norish` |
| Upstream docs | [Norish]                                                                                       |

## Secrets

- `secrets/norish.enc.yaml`
- `secrets/norish-gate.enc.yaml`
- `secrets/norish-postgres.enc.yaml`

## Setup

1. Create the client `norish` in [Pocket ID](pocket-id.md#setup) and store its secret.
2. Sign in with a user in `admins` first. The first account becomes the admin, and Norish then closes registration.
3. **Settings → Admin → General:** turn on **Allow new user registration**, so other Pocket ID users get an account.
4. Check: a user in `norish` can sign in, on the LAN and from the internet.

## Gotchas

- `master-key` must be standard base64: `head -c 32 /dev/urandom | base64`.
- AI settings are copied into the database at the first start. Later changes to `ai` in the chart have no effect there.

[gate]: oauth2-proxy.md
[pocket-id]: pocket-id.md
[oauth2-proxy]: oauth2-proxy.md
[cloudnative-pg]: cloudnative-pg.md
[ollama]: ollama.md
[cloudflared]: cloudflared.md
[cert-manager]: cert-manager.md
[CloudNativePG]: cloudnative-pg.md
[Norish]: https://docs.norish.dev/
