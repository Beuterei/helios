# local-path-raid

Provides StorageClass `raid`: each volume is the directory `/mnemosyne/k8s/<namespace>/<claim>` on the ZFS raidz2 pool `mnemosyne`. NixOS owns the pool. Files can be copied into that directory on the host. A claim recreated under the same name gets the same directory, and its files, back.

`local-path` on the NVMe stays the default. A claim lands on the pool only if it sets `storageClassName: raid`.

The reclaim policy is `Retain`. Deleting a claim leaves its PV `Released` and its directory on the pool. Delete both by hand once the data is not needed.

StorageClass parameters cannot change. A change to `storageClass` in the release fails the upgrade until the old class is deleted: `kubectl delete sc raid`, then reconcile. Volumes already bound keep working, because they do not refer back to the class.

Velero backs up every pod volume by default (`defaultVolumesToFsBackup`). That includes `raid` volumes, so a large one goes to S3 every night. Exclude it per pod with `backup.velero.io/backup-volumes-excludes: <volume>` if it should not be backed up.

## Flux

`sources/local-path-provisioner.yaml` pins the upstream git repo at the tag k3s bundles. `platform/local-path-raid.yaml` installs a second provisioner from its chart in `kube-system`. It is separate because k3s rewrites the config of its own provisioner on restart.

## Rebuild

1. The pool is imported and `/mnemosyne/k8s` is mounted (`zfs list mnemosyne/k8s`).
2. Reconcile.

## Check

HelmRelease `local-path-raid` is Ready. `kubectl get sc` lists `raid` with provisioner `cluster.local/local-path-raid`, not default. A test claim with `storageClassName: raid` binds once a pod uses it, and its directory appears under `/mnemosyne/k8s`.
