# jellyfin

The library is on the ZFS pool through StorageClass `raid` (see [local-path-raid](local-path-raid.md)). Users, libraries, and metadata are in the config claim on the NVMe.

[velero](velero.md) excludes the namespace.

## Flux

Flux applies `apps/jellyfin.yaml` in namespace `jellyfin`, from `charts/jellyfin`. TLS is the reflected certificate. The host is a Blocky mapping in `dns/blocky.yaml` and has no tunnel route. Its network policy admits only Traefik, so a route added in the Cloudflare dashboard would not connect either.

The media claim is mounted read-only, so Jellyfin cannot delete or rewrite files. Add media on the host:

```sh
cp -r <files> /mnemosyne/k8s/jellyfin/jellyfin-media/
```

The directory is mode 0777. Jellyfin runs as uid 1000 and needs read access only. In Jellyfin, a library folder is a path under `/media`.

Transcoding runs on the GPU through NVENC and NVDEC. The pod holds one of the two `nvidia.com/gpu-all` slots from [generic-cdi-plugin](generic-cdi-plugin.md). A transcode needs a few hundred MiB of video memory. When Ollama has filled the card, a transcode fails instead of falling back to the CPU. The cache is an `emptyDir`, so transcodes do not outlive the pod.

## Secrets

The Jellyfin SOPS secret holds the Pocket ID client secret. It is mounted as a file, and the sign-in plugin reads it at each sign-in, so the secret stays out of the config claim.

## Sign-in

The web page offers [Pocket ID](pocket-id.md) through the third-party plugin SSO-OIDC-Authentication, because Jellyfin has no OpenID Connect of its own. Members of **jellyfin** are normal users, members of **admins** are admins, and anyone else is refused. The role mapping overwrites a user's permissions at each sign-in.

The button exists only on the web page, so TV and phone apps sign in with Quick Connect. The password form stays on for the local admin.

## Rebuild

1. The pool is imported and StorageClass `raid` exists. See [local-path-raid](local-path-raid.md).
2. The reflected TLS secret is in this namespace.
3. Reconcile and wait until both claims are Bound.
4. Open the host and run the setup wizard: create the admin account and add the libraries from `/media`.
5. Under **Dashboard → Playback → Transcoding**, set hardware acceleration to **NVIDIA NVENC**. Turn on hardware decoding for H264, HEVC, HEVC 10bit, VP9, and AV1, and turn on hardware encoding. The setting lives in the config claim, so it is set again after a lost claim.
6. In Pocket ID, create the group `jellyfin` and a confidential client with the custom client ID `jellyfin` and PKCE on. The callback URL is `https://<host>/sso/OIDC/Callback/pocketid`, where the host is `publicURL` in `charts/jellyfin/values.yaml`. Allow `jellyfin` and `admins` on the client. Set the client launch URL to `https://<host>/sso/OIDC/Start/pocketid`, because the plain host stops at the Jellyfin sign-in page.
7. Copy the client secret into the Jellyfin secret and reconcile. Pocket ID shows it only once.

```sh
task sops:edit -- secrets/jellyfin-oidc.enc.yaml
```

8. Under **Dashboard → Plugins → Repositories**, add `https://raw.githubusercontent.com/aussierk/jellyfin-plugin-oidc/main/manifest.json`. Install **SSO-OIDC-Authentication** from the catalog and restart Jellyfin.
9. In the plugin, add a provider and run **Test Connection** before saving:

| Field | Value |
| --- | --- |
| Provider ID | `pocketid` |
| Issuer URL | `https://auth.luisbeu.de` |
| Client ID | `jellyfin` |
| Client Secret | empty |
| Client Secret File | `/run/secrets/jellyfin-oidc/client-secret` |
| Scopes | `openid profile email groups` |
| Role Claim Path | `groups` |
| Username Claim | `preferred_username` |

10. On the **Role Mappings** tab, map `admins` to Administrator with all libraries, and `jellyfin` to playback, transcoding, and the libraries to share. Leave the fallback role empty, because it would admit users in neither group.
11. Under **General → Link Existing Accounts**, link each existing account to `pocketid` with its Pocket ID username. The plugin never matches an admin by name, so an admin needs the link. Leave **Migrate local users to SSO** off, because it takes the password away from a linked account.
12. Turn on **Quick Connect** under **Dashboard → General**.

## Check

HelmRelease `jellyfin` is Ready, and the host shows the Jellyfin sign-in page on the LAN. The page has a Pocket ID button, and it signs in. `/mnemosyne/k8s/jellyfin/jellyfin-media` exists on the host. While a client plays a transcoded stream, the host shows an encoder session:

```sh
nvidia-smi --query-gpu=encoder.stats.sessionCount --format=csv
```

## Break-glass

When Pocket ID is down, sign in with the local admin password on the normal form.

## Restore

Nothing to restore. On a lost config claim, run the setup wizard again, point the libraries at `/media`, and repeat Rebuild from step 5. The Pocket ID client and its secret stay valid. The media stays on the pool. A recreated media claim finds the same directory.
