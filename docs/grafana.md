# grafana

Dashboards for the metrics and alerts in [monitoring](monitoring.md).

## Overview

|               |                                                           |
| ------------- | --------------------------------------------------------- |
| URL           | <https://grafana.luisbeu.de>                              |
| Access        | LAN                                                       |
| Sign-in       | Pocket ID: `grafana` views, `admins` administers          |
| Namespace     | `monitoring`                                              |
| Deployed by   | `platform/monitoring/grafana-operator.yaml`, `monitoring` |
| Depends on    | [monitoring], [pocket-id], [cert-manager]                 |
| Data          | None. Dashboards and datasources are in git               |
| Backup        | None needed                                               |
| Upstream docs | [Grafana], [Grafana Operator]                             |

## Secrets

- `secrets/grafana.enc.yaml`

## Setup

1. Create the client `grafana` in [Pocket ID](pocket-id.md#setup) and store its secret.
2. Check: the host signs in through Pocket ID and the Helios dashboard shows data.

## Operations

**Pocket ID is down.**

The login form is off, so only the API is reachable, with the generated admin:

```sh
kubectl -n monitoring port-forward svc/grafana-service 3000
kubectl -n monitoring get secret grafana-admin-credentials -o jsonpath='{.data.GF_SECURITY_ADMIN_PASSWORD}' | base64 -d
```

## Gotchas

- Change dashboards in `monitoring/dashboards/helios.json`. The operator overwrites edits made in the UI.
- User preferences are lost when the pod restarts.

[monitoring]: monitoring.md
[pocket-id]: pocket-id.md
[cert-manager]: cert-manager.md
[Grafana]: https://grafana.com/docs/grafana/latest/
[Grafana Operator]: https://grafana.github.io/grafana-operator/docs/
