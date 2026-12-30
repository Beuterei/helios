# open-webui

Chat interface for the local models in [ollama](ollama.md).

## Overview

|               |                                                                          |
| ------------- | ------------------------------------------------------------------------ |
| URL           | <https://chat.luisbeu.de>                                                |
| Access        | LAN                                                                      |
| Sign-in       | Pocket ID through the [gate]: `open_webui`, or `admins` as admin         |
| Namespace     | `ai`                                                                     |
| Deployed by   | `apps/open-webui.yaml`, `apps/oauth2-proxy-open-webui.yaml`              |
| Depends on    | [ollama], [pocket-id], [oauth2-proxy], [cert-manager]                    |
| Data          | `open-webui` (accounts and chats)                                        |
| Backup        | Velero. Restore: `task backup:restore -- ai`, which also restarts Ollama |
| Upstream docs | [Open WebUI]                                                             |

## Secrets

- `secrets/open-webui-gate.enc.yaml`

## Setup

1. Create the client `open-webui` in [Pocket ID](pocket-id.md#setup) and store its secret.
2. Sign in with a user in `admins` first.
3. Check: a chat with one of the models answers.

## Gotchas

- The client ID is `open-webui`, but the group is `open_webui`.

[gate]: oauth2-proxy.md
[ollama]: ollama.md
[pocket-id]: pocket-id.md
[oauth2-proxy]: oauth2-proxy.md
[cert-manager]: cert-manager.md
[Open WebUI]: https://docs.openwebui.com/
