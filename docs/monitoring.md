# monitoring

Metrics and alerts for the cluster, the host hardware, the UPS, and the backups.

Alerts go to Telegram, and healthchecks.io reports when the cluster itself is dead.

## Overview

|               |                                                                                        |
| ------------- | -------------------------------------------------------------------------------------- |
| URL           | None. Use [Grafana]                                                                    |
| Access        | Cluster                                                                                |
| Sign-in       | None                                                                                   |
| Namespace     | `monitoring`                                                                           |
| Deployed by   | `platform/monitoring/kube-prometheus-stack.yaml`, `monitoring`                         |
| Depends on    | The NUT, smartctl, and NVIDIA exporters from `nixos-config`, healthchecks.io, Telegram |
| Data          | Prometheus history                                                                     |
| Backup        | None. History starts empty                                                             |
| Upstream docs | [kube-prometheus-stack], [Alertmanager], [healthchecks.io]                             |

| healthchecks.io check | Pinged while                                       | Silent means                                                  |
| --------------------- | -------------------------------------------------- | ------------------------------------------------------------- |
| `helios-watchdog`     | Prometheus and Alertmanager work                   | The cluster, its internet link, or the alert pipeline is down |
| `helios-volumes`      | The Velero backups are fresh and none failed       | A [Velero] backup broke                                       |
| `helios-postgres`     | Every database has a fresh backup and archives WAL | A [database] backup broke                                     |

## Secrets

- `secrets/healthchecks.enc.yaml`
- `secrets/telegram.enc.yaml`

## Setup

1. Only if the checks are gone: create the three checks above and store their ping URLs. Use a simple schedule with period and grace a little above `repeat_interval` in the HelmRelease.
2. Only if the bot is gone: create one with `@BotFather`, send it a message (a bot cannot start a chat), and store the token and chat ID. The ID is `message.chat.id` in the bot API's `getUpdates`.
3. Check: the three checks are up, and a test alert arrives in Telegram.

   ```sh
   kubectl -n monitoring port-forward svc/kube-prometheus-stack-alertmanager 9093 &
   curl -H 'Content-Type: application/json' -d '[{"labels":{"alertname":"Test","severity":"warning"},"annotations":{"summary":"Test alert"}}]' http://localhost:9093/api/v2/alerts
   ```

`helios-volumes` and `helios-postgres` stay silent until the first backups have run.

## Operations

- **A backup check is silent:** the Backups row in Grafana names the failing backup. The objects behind it:

  ```sh
  kubectl -n velero get backups.velero.io --sort-by=.metadata.creationTimestamp
  kubectl get backups.postgresql.cnpg.io -A --sort-by=.metadata.creationTimestamp
  ```

- **Planned downtime:** pause the checks in healthchecks.io first.

## Gotchas

- Power cut alerts reach Telegram only while the router still has power.
- New databases are covered automatically, as long as their Barman server is named `postgres`.

[Grafana]: grafana.md
[kube-prometheus-stack]: https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack
[Alertmanager]: https://prometheus.io/docs/alerting/latest/alertmanager/
[healthchecks.io]: https://healthchecks.io/docs/
[Velero]: velero.md
[database]: cloudnative-pg.md
