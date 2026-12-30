# cloudnative-pg

Runs one Postgres cluster named `postgres` for each of Paperless, Norish, Pocket ID, and Home Assistant, and backs them up to object storage.

## Overview

|               |                                                                           |
| ------------- | ------------------------------------------------------------------------- |
| URL           | None. `postgres-rw` inside each app namespace                             |
| Access        | Cluster                                                                   |
| Sign-in       | None                                                                      |
| Namespace     | `cnpg-system` for the operator, the app namespace for each database       |
| Deployed by   | `platform/cloudnative-pg`, `templates/cluster.yaml` in each app chart     |
| Depends on    | [cert-manager], Hetzner bucket `backup-lb`                                |
| Data          | One `postgres-1` claim per app                                            |
| Backup        | Base backups and WAL in `backup-lb/cnpg/<app>`. Velero skips these claims |
| Upstream docs | [CloudNativePG], [Barman Cloud plugin]                                    |

## Secrets

- `secrets/cnpg-s3.enc.yaml`
- `secrets/<app>-postgres.enc.yaml`

## Setup

1. **Before Flux creates the databases**, move the old backups in bucket `backup-lb` away from `cnpg/<app>/`, for example to `cnpg-old/<app>/`. A new database refuses to archive into a path that already holds WAL, so it would run without backups.
2. Check: every cluster is healthy, and continuous archiving is `True`.

   ```sh
   kubectl get clusters.postgresql.cnpg.io -A
   kubectl get clusters.postgresql.cnpg.io -A \
     -o custom-columns='NS:.metadata.namespace,ARCHIVING:.status.conditions[?(@.type=="ContinuousArchiving")].status'
   ```

## Operations

**Restore one database from its backup**

1. Suspend the app: `flux suspend helmrelease -n <namespace> <app>`.
2. Delete Cluster `postgres` in that namespace.
3. Apply a Cluster with the same name, storage, owner secret, and plugin, but with [`bootstrap.recovery`](https://cloudnative-pg.io/docs/) instead of `initdb`. Read from ObjectStore `s3` with `serverName: postgres`, and set the annotation `cnpg.io/skipEmptyWalArchiveCheck: enabled`.
4. Leave the HelmRelease suspended while the recovered cluster is in use. The chart renders `initdb`, which cannot change on an existing cluster.

**Change a database password**

Run `ALTER USER` in Postgres first, then edit the secret.

[Reloader](reloader.md) restarts the app, but does not change the password in the database.

## Gotchas

- In `<app>-postgres`, `username` must equal `postgres.user` in the app chart, and the password must be URL-safe.
- Reflector copies `cnpg-s3` into the app namespaces named in its annotations.
- Backup times in the app charts use the operator's clock, which is `TZ` in the operator release.
- Keep the server name `postgres`. The backup alerts in [monitoring](monitoring.md) read that name.

[cert-manager]: cert-manager.md
[CloudNativePG]: https://cloudnative-pg.io/docs/
[Barman Cloud plugin]: https://github.com/cloudnative-pg/plugin-barman-cloud
