# monitoring

Prometheus, Alertmanager, node-exporter, and kube-state-metrics from kube-prometheus-stack, plus the dead man's switch for backups. Prometheus keeps its database on `local-path`, and Velero excludes the namespace, so a rebuilt cluster starts with empty history. node-exporter reads the host's hwmon sensors, so disk, CPU, board, and RAM temperatures and fan speeds need no extra exporter. [grafana](grafana.md) shows the data.

UPS, SMART, and NVIDIA data come from exporters on the host, because the hardware is attached there. An outage alert reaches Telegram only while the router and the internet link still have power.

Backup health is read from the API objects. kube-state-metrics turns the Velero `Backup`, CloudNativePG `Cluster`, and Barman `ObjectStore` objects into metrics, because Velero clears its own backup metrics when its pod restarts and the objects keep their status. Alert `HeartbeatVolumes` fires only while the last daily and monthly Velero backups are fresh and no newer backup failed. Alert `HeartbeatPostgres` fires only while every Cluster the API lists has a fresh base backup, a successful last backup, and working WAL archiving, so a new database is covered without a change here. `Watchdog` always fires. Alertmanager repeats each of the three as a ping to its own healthchecks.io check and never sends a resolved notification, because healthchecks.io would count that as a ping. A stale or failed backup, a missing series, and a dead Prometheus or Alertmanager all stop the pings the same way, so healthchecks.io alerts from outside the cluster. A silent backup check beside a live watchdog means a backup broke, and three silent checks mean the cluster or the pipeline is down.

The ObjectStore metrics read the Barman server named after the Cluster, `postgres`. A Cluster with another server name stops `HeartbeatPostgres` until the kube-state-metrics config in the HelmRelease reads that name too.

## Flux

Flux applies `platform/monitoring/kube-prometheus-stack.yaml` in namespace `monitoring` from layer `monitoring-stack`, which waits for secrets because Alertmanager mounts the healthchecks and Telegram secrets. The freshness limits, the heartbeat alerts, and the alerts that name a broken backup are in `monitoring/rules-backups.yaml`, applied by layer `monitoring`. Prometheus selects monitors and rules from every namespace. Other alerts of severity warning or critical go to Telegram, and Grafana shows all of them. The scrape configs for the exporters on the host are in `monitoring/scrape-host.yaml`, the UPS alerts in `monitoring/rules-ups.yaml`, and the alerts for disks, the GPU, temperatures, fans, and memory kills in `monitoring/rules-hardware.yaml`.

## Secrets

The healthchecks SOPS secret holds one ping URL per check: `watchdog-ping-url`, `volumes-ping-url`, and `postgres-ping-url`. The Telegram SOPS secret holds `bot-token` and `chat-id`. Alertmanager reads each as a file.

## Rebuild

1. In healthchecks.io, create the checks `helios-watchdog`, `helios-volumes`, and `helios-postgres`. Use a simple schedule. Set each period above the `repeat_interval` of its route in `platform/monitoring/kube-prometheus-stack.yaml`, because Alertmanager sends the repeat on its next group tick, and set the grace to about one period, so a restart of Alertmanager does not alert.
2. Put each check's ping URL into the secret:

```sh
task sops:edit -- secrets/healthchecks.enc.yaml
```

3. In Telegram, create a bot with `@BotFather` and send the bot a message, because a bot cannot start a chat. Read the chat ID from `message.chat.id` at `https://api.telegram.org/bot<token>/getUpdates`. Put the token and the chat ID into the secret:

```sh
task sops:edit -- secrets/telegram.enc.yaml
```

4. On the host, enable the NUT, smartctl, and NVIDIA GPU exporters in the NixOS configuration.

5. Reconcile, and wait until HelmRelease `kube-prometheus-stack` and Kustomization `monitoring` are Ready.

## Check

HelmRelease `kube-prometheus-stack` is Ready. In Prometheus every target is up, and `Watchdog`, `HeartbeatVolumes`, and `HeartbeatPostgres` are firing:

```sh
kubectl -n monitoring port-forward svc/kube-prometheus-stack-prometheus 9090
```

The three healthchecks.io checks are up, and the Heartbeats tile on the Helios dashboard shows each as pinging.

A test alert arrives in Telegram:

```sh
kubectl -n monitoring port-forward svc/kube-prometheus-stack-alertmanager 9093 &
curl -H 'Content-Type: application/json' -d '[{"labels":{"alertname":"Test","severity":"warning"},"annotations":{"summary":"Test alert"}}]' http://localhost:9093/api/v2/alerts
```

## Break-glass

When a backup check goes silent, the Backups row on the Helios dashboard and the alerts `VeleroBackupStale`, `VeleroBackupMissing`, `VeleroBackupFailed`, `PostgresBackupStale`, `PostgresBackupFailed`, and `PostgresWALArchivingFailing` name the part that broke. The objects behind them:

```sh
kubectl -n velero get backups.velero.io --sort-by=.metadata.creationTimestamp
kubectl get backups.postgresql.cnpg.io -A --sort-by=.metadata.creationTimestamp
kubectl get clusters.postgresql.cnpg.io -A
```

Pause a check in healthchecks.io before planned downtime, so the silence does not alert.
