# jellyfin

Media server for the library on the ZFS pool.

## Overview

|               |                                                                                                    |
| ------------- | -------------------------------------------------------------------------------------------------- |
| URL           | <https://media.luisbeu.de>                                                                         |
| Access        | LAN                                                                                                |
| Sign-in       | Pocket ID in the browser: `jellyfin` or `admins`. Quick Connect on TVs and phones. One local admin |
| Namespace     | `jellyfin`                                                                                         |
| Deployed by   | `apps/jellyfin.yaml`, `charts/jellyfin`                                                            |
| Depends on    | [local-path-raid], [generic-cdi-plugin] for the GPU, [pocket-id], [cert-manager]                   |
| Data          | `jellyfin-media` on the pool, `jellyfin-config` (users, libraries, plugins) on the NVMe            |
| Backup        | None. The media is too large for the bucket, and the config is set up again                        |
| Upstream docs | [Jellyfin], [SSO plugin]                                                                           |

## Secrets

- `secrets/jellyfin-oidc.enc.yaml`

## Security exceptions

| Skipped | Why                                          | Instead                                             |
| ------- | -------------------------------------------- | --------------------------------------------------- |
| Gate    | TV and phone apps cannot follow its redirect | Pocket ID in the browser, Quick Connect in the apps |

## Setup

1. Put media into `/mnemosyne/k8s/jellyfin/jellyfin-media/` on the host, if the pool is empty.
2. Open the host and finish the wizard: create the local admin and add the libraries from `/media`.
3. **Dashboard → Playback → Transcoding:** choose NVIDIA NVENC. Turn on hardware encoding, and decoding for H264, HEVC, HEVC 10bit, VP9, and AV1.
4. **Dashboard → General:** turn on Quick Connect.
5. Create the client `jellyfin` in [Pocket ID](pocket-id.md#setup) and store its secret.
6. **Dashboard → Plugins → Repositories:** add `https://raw.githubusercontent.com/aussierk/jellyfin-plugin-oidc/main/manifest.json`, install **SSO-OIDC-Authentication**, and restart Jellyfin.
7. Add a provider in the plugin and run **Test Connection** before saving:

   | Field              | Value                                      |
   | ------------------ | ------------------------------------------ |
   | Provider ID        | `pocketid`                                 |
   | Issuer URL         | `https://auth.luisbeu.de`                  |
   | Client ID          | `jellyfin`                                 |
   | Client Secret      | Leave empty                                |
   | Client Secret File | `/run/secrets/jellyfin-oidc/client-secret` |
   | Scopes             | `openid profile email groups`              |
   | Role Claim Path    | `groups`                                   |
   | Username Claim     | `preferred_username`                       |

8. **Role Mappings:** map `admins` to Administrator with all libraries, and `jellyfin` to playback, transcoding, and the shared libraries. Leave the fallback role empty, or everyone gets in.
9. **General → Link Existing Accounts:** link the local admin to `pocketid` with its Pocket ID username. Leave **Migrate local users to SSO** off, because it removes the local password.
10. Check: the Pocket ID button signs in, and this shows a session while a client plays a transcoded stream.

    ```sh
    nvidia-smi --query-gpu=encoder.stats.sessionCount --format=csv
    ```

## Operations

- **Add media:** copy it into `/mnemosyne/k8s/jellyfin/jellyfin-media/` on the host, or use `jf-pull` from `nixos-config`.
- **Pocket ID is down:** sign in with the local admin.

## Gotchas

- The media claim is read-only in the pod, so Jellyfin cannot delete or rename files.
- Transcoding shares video memory with [Ollama](ollama.md). When the card is full, a transcode fails instead of using the CPU.
- Each Pocket ID sign-in resets the user's permissions to the role mapping.

[local-path-raid]: local-path-raid.md
[generic-cdi-plugin]: generic-cdi-plugin.md
[pocket-id]: pocket-id.md
[cert-manager]: cert-manager.md
[Jellyfin]: https://jellyfin.org/docs/
[SSO plugin]: https://github.com/aussierk/jellyfin-plugin-oidc
