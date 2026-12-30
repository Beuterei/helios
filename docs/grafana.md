# grafana

Grafana, run by the Grafana Operator, with Prometheus and Alertmanager from [monitoring](monitoring.md) as datasources. The folder `Helios` holds the Helios dashboard and Node Exporter Full from grafana.com. Datasources and dashboards are objects in git, so Grafana keeps no claim and a restart loses only user preferences. The Helios dashboard is the home page for everyone, set in `monitoring/grafana.yaml`. The operator overwrites a dashboard changed in the UI, so a change goes into `monitoring/dashboards/helios.json`.

## Flux

Layer `monitoring-stack` applies the operator from `platform/monitoring/grafana-operator.yaml`, and the chart applies its CRDs on each upgrade. Layer `monitoring` applies `monitoring/grafana.yaml`, the datasources, and the dashboards in namespace `monitoring`, after the CRDs are Ready. TLS is the reflected certificate. The host is `root_url` in `monitoring/grafana.yaml` and the Ingress there, and the same name is a Blocky mapping in `dns/blocky.yaml`. Only Traefik may reach Grafana, and the tunnel does not serve it, so it is LAN only.

## Secrets

The Grafana SOPS secret holds the Pocket ID client secret, which Grafana reads from the environment. The operator generates Secret `grafana-admin-credentials` and calls the Grafana API with it.

## Sign-in

Grafana sends the browser to Pocket ID itself, and its login form is off. Members of **grafana** open it as viewers, and members of **admins** as admins. Accounts are created at the first sign-in.

## Rebuild

1. The reflected TLS secret is in namespace `monitoring`.
2. In Pocket ID, create the group `grafana` and a confidential client with the custom client ID `grafana` and PKCE on. The callback URL is `https://<host>/login/generic_oauth`, where the host is `root_url` in `monitoring/grafana.yaml`. Allow `grafana` and `admins` on the client.
3. Copy the client secret into the Grafana secret. Pocket ID shows it only once.

```sh
task sops:edit -- secrets/grafana.enc.yaml
```

4. Reconcile.

## Check

Grafana `grafana` in namespace `monitoring` reports a complete stage, and the GrafanaDatasource and GrafanaDashboard objects are synchronized:

```sh
kubectl -n monitoring get grafanas,grafanadatasources,grafanadashboards
```

The host signs in through Pocket ID, and the Helios dashboard shows data in every row.

## Break-glass

The login form is off, so the generated admin reaches only the API. Port-forward the service and use the credentials from Secret `grafana-admin-credentials`:

```sh
kubectl -n monitoring port-forward svc/grafana-service 3000
kubectl -n monitoring get secret grafana-admin-credentials -o jsonpath='{.data.GF_SECURITY_ADMIN_PASSWORD}' | base64 -d
```
