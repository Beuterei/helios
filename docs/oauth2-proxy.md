# oauth2-proxy

Sign-in gate in front of Paperless, Open WebUI, and Norish.

A request without a Pocket ID session never reaches the app.

## Overview

|               |                                                          |
| ------------- | -------------------------------------------------------- |
| URL           | None of its own. It serves the host of the app behind it |
| Access        | LAN. The Norish gate also serves the internet            |
| Sign-in       | Pocket ID: the groups in each release                    |
| Namespace     | `paperless`, `ai`, `norish`                              |
| Deployed by   | `apps/oauth2-proxy-<app>.yaml`, `charts/oauth2-proxy`    |
| Depends on    | [pocket-id], [cert-manager]                              |
| Data          | None                                                     |
| Backup        | None needed                                              |
| Upstream docs | [oauth2-proxy]                                           |

## Secrets

- `secrets/paperless-gate.enc.yaml`
- `secrets/open-webui-gate.enc.yaml`
- `secrets/norish-gate.enc.yaml`

## Setup

1. Create the three clients in [Pocket ID](pocket-id.md#setup) and store their secrets.
2. Check: each app host redirects to Pocket ID in a private window.

## Gotchas

- A new cookie secret signs everyone out of that app. It must be URL-safe.
- Losing a group in Pocket ID takes effect at the next cookie refresh, not at once.

[pocket-id]: pocket-id.md
[cert-manager]: cert-manager.md
[oauth2-proxy]: https://oauth2-proxy.github.io/oauth2-proxy/
