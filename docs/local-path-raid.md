# local-path-raid

StorageClass `raid`: volumes on the ZFS pool, for data that is too big for the NVMe.

## Overview

|               |                                                                        |
| ------------- | ---------------------------------------------------------------------- |
| URL           | None                                                                   |
| Access        | Cluster                                                                |
| Sign-in       | None                                                                   |
| Namespace     | `kube-system`                                                          |
| Deployed by   | `platform/local-path-raid.yaml`, `sources/local-path-provisioner.yaml` |
| Depends on    | ZFS pool `mnemosyne` from `nixos-config`                               |
| Data          | `/mnemosyne/k8s/<namespace>/<claim>` on the host                       |
| Backup        | Velero, unless the namespace or claim is excluded                      |
| Upstream docs | [local-path-provisioner]                                               |

## Setup

1. Import or create the pool. See "Data pool" in the `nixos-config` README.
2. Check: the dataset is mounted, and `raid` exists and is not the default class.

   ```sh
   zfs list mnemosyne/k8s
   kubectl get sc
   ```

## Operations

- **Free a deleted volume:** delete the `Released` PV and its directory by hand. The reclaim policy is `Retain`.
- **Change the StorageClass settings:** run `kubectl delete sc raid`, then reconcile. The fields are immutable, and bound volumes keep working.

## Gotchas

- A claim uses the pool only with `storageClassName: raid`. The default is `local-path` on the NVMe.
- A claim recreated under the same name gets its old files back.
- Velero copies `raid` volumes to S3 every night. Label a large claim `helios.luisbeu.de/backup: skip`.

[local-path-provisioner]: https://github.com/rancher/local-path-provisioner
