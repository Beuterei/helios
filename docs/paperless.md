# paperless

Document archive, with a WebDAV inbox that scanners and phones upload to.

## Overview

|               |                                                                                                                    |
| ------------- | ------------------------------------------------------------------------------------------------------------------ |
| URL           | <https://paperless.luisbeu.de>, <https://webdav-paperless.luisbeu.de>                                              |
| Access        | LAN                                                                                                                |
| Sign-in       | Pocket ID through the [gate]: `paperless`, or `admins` as admin. WebDAV has its own password                       |
| Namespace     | `paperless`                                                                                                        |
| Deployed by   | `apps/paperless.yaml`, `charts/paperless`, `apps/oauth2-proxy-paperless.yaml`                                      |
| Depends on    | [pocket-id], [oauth2-proxy], [cloudnative-pg], [ollama], [cert-manager]                                            |
| Data          | `paperless-media` (documents), `paperless-data`, `paperless-consume` (inbox), Postgres, `paperless-broker` (queue) |
| Backup        | Velero for media, data, and consume, [CloudNativePG] for Postgres. Restore: `task backup:restore -- paperless`     |
| Upstream docs | [Paperless-ngx]                                                                                                    |

## Secrets

- `secrets/paperless.enc.yaml`
- `secrets/paperless-webdav.enc.yaml`
- `secrets/paperless-gate.enc.yaml`
- `secrets/paperless-postgres.enc.yaml`

## Security exceptions

| Skipped         | Why                                                                | Instead                                         |
| --------------- | ------------------------------------------------------------------ | ----------------------------------------------- |
| Gate for WebDAV | Scanners and phones send a password and cannot follow its redirect | WebDAV password. The share holds only the inbox |

## Setup

1. Create the client `paperless` in [Pocket ID](pocket-id.md#setup) and store its secret.
2. Sign in with a user in `admins` first.
3. Check: a PDF uploaded over WebDAV shows up in the archive.

## Gotchas

- The documents and the database belong together. Restore both or neither.
- AI features work only after [Ollama](ollama.md) has pulled its models.

[gate]: oauth2-proxy.md
[pocket-id]: pocket-id.md
[oauth2-proxy]: oauth2-proxy.md
[cloudnative-pg]: cloudnative-pg.md
[ollama]: ollama.md
[cert-manager]: cert-manager.md
[CloudNativePG]: cloudnative-pg.md
[Paperless-ngx]: https://docs.paperless-ngx.com/
