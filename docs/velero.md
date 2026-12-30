# velero

Backs up the files in the app claims to object storage, daily and monthly.

## Overview

|               |                                       |
| ------------- | ------------------------------------- |
| URL           | None                                  |
| Access        | Cluster                               |
| Sign-in       | None                                  |
| Namespace     | `velero`                              |
| Deployed by   | `platform/velero`                     |
| Depends on    | Hetzner bucket `backup-lb`            |
| Data          | `/var/lib/velero` on the host (cache) |
| Backup        | Is the backup: `backup-lb/velero`     |
| Upstream docs | [Velero]                              |

| Not in the backup                                               | Why                                    |
| --------------------------------------------------------------- | -------------------------------------- |
| Postgres claims                                                 | [cloudnative-pg] backs them up         |
| `ollama`, `paperless-broker`, `norish-valkey`, `mosquitto-data` | Rebuilt or downloaded again            |
| Namespace `jellyfin`                                            | The media is too large for the bucket  |
| Namespace `monitoring`                                          | Metrics history is not worth the space |
| Secrets                                                         | In git, encrypted                      |

## Secrets

- `secrets/velero-s3.enc.yaml`

## Security exceptions

| Skipped                 | Why                                              | Instead                                  |
| ----------------------- | ------------------------------------------------ | ---------------------------------------- |
| Unprivileged node agent | It reads the volumes of other pods from the host | Nothing is published outside the cluster |

## Setup

1. Only if the bucket is gone: create `backup-lb` in Hetzner Object Storage, in the location that `s3Url` in the HelmRelease names. Key `cloud` in the secret is an [AWS credentials file](https://github.com/vmware-tanzu/velero-plugin-for-aws#set-permissions-for-velero).
2. Check: the storage location is Available, and the first daily backup is Completed.

   ```sh
   kubectl -n velero get backupstoragelocations,backups.velero.io
   ```

## Operations

**Restore a namespace:** `ai`, `paperless`, `norish`, `pocket-id`, or `home-assistant`.

The claims must already be Bound.

This stops the apps, overwrites the files, and starts the apps again.

```sh
task backup:restore -- <namespace>                 # latest daily backup
task backup:restore -- <namespace> <backup name>   # a specific one
```

If it fails, the HelmReleases stay suspended.

Fix the cause and run it again.

Databases are [restored separately](cloudnative-pg.md#operations).

## Gotchas

- A claim is copied only while a pod mounts it.
- Files are copied live, so a file that is being written can be inconsistent. Open WebUI keeps its accounts in SQLite, so this applies to them.
- New claims are included by default. Label one `helios.luisbeu.de/backup: skip` to leave it out.

[Velero]: https://velero.io/docs/
[cloudnative-pg]: cloudnative-pg.md
