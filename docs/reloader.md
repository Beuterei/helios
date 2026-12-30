# reloader

Restarts pods when a Secret they read changes.

## Overview

|               |                          |
| ------------- | ------------------------ |
| URL           | None                     |
| Access        | Cluster                  |
| Sign-in       | None                     |
| Namespace     | `kube-system`            |
| Deployed by   | `platform/reloader.yaml` |
| Depends on    | None                     |
| Data          | None                     |
| Backup        | None needed              |
| Upstream docs | [Reloader]               |

## Setup

None. Flux does everything.

## Gotchas

- It watches every namespace. Opt a workload out with the annotation `reloader.stakater.com/auto: "false"`.
- ConfigMap changes do not restart pods.
- A database password needs `ALTER USER` first. See [cloudnative-pg](cloudnative-pg.md#operations).

[Reloader]: https://github.com/stakater/Reloader
