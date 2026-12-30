# home-assistant

Smart home: Home Assistant, Zigbee2MQTT, and the Mosquitto MQTT broker.

## Overview

|               |                                                                                                                 |
| ------------- | --------------------------------------------------------------------------------------------------------------- |
| URL           | <https://home.luisbeu.de>, <https://zigbee.luisbeu.de>, `mqtt.luisbeu.de:1883`                                  |
| Access        | LAN, and Home Assistant Cloud for Google Assistant and the door buzzer                                          |
| Sign-in       | Home Assistant accounts. Zigbee2MQTT asks for `frontend-auth-token`                                             |
| Namespace     | `home-assistant`                                                                                                |
| Deployed by   | `apps/home-assistant.yaml`, `charts/home-assistant`                                                             |
| Depends on    | [generic-cdi-plugin] for the ConBee, [cloudnative-pg], [cert-manager]                                           |
| Data          | `home-assistant-config`, `zigbee2mqtt-data` (paired devices), `mosquitto-data`, Postgres (history)              |
| Backup        | Velero for the first two claims, [CloudNativePG] for Postgres. Restore: `task backup:restore -- home-assistant` |
| Upstream docs | [Home Assistant], [Zigbee2MQTT], [Mosquitto]                                                                    |

## Secrets

- `secrets/home-assistant.enc.yaml`
- `secrets/zigbee2mqtt.enc.yaml`
- `secrets/mosquitto.enc.yaml`
- `secrets/home-assistant-postgres.enc.yaml`

## Security exceptions

| Skipped                           | Why                                                               | Instead                                        |
| --------------------------------- | ----------------------------------------------------------------- | ---------------------------------------------- |
| Gate for Home Assistant           | The companion app and the kiosk tablet cannot follow its redirect | Home Assistant accounts                        |
| TLS for MQTT                      | The Nuki lock speaks only plain MQTT                              | A password per client, and an ACL for the lock |
| Egress to the LAN limited by port | Each device type uses its own ports                               | Internet egress only on ports 80 and 443       |

## Setup

1. Open Home Assistant and create the owner account.
2. Pair every Zigbee device again under <https://zigbee.luisbeu.de>, or [copy in an old `zigbee2mqtt-data`](#operations). Names come back by themselves, because they are in git.
3. Add the integrations:

   | Integration                     | Settings                                                                                                                  |
   | ------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
   | MQTT                            | Broker `mosquitto`, user `homeassistant`, password `homeassistant-password`                                               |
   | ESPHome                         | Each device by its reserved address, with its API key from the esp-home repo                                              |
   | Nuki                            | In the Nuki app under Smart Home → MQTT: host `mqtt.luisbeu.de`, user `nuki`, password `nuki-password`, auto discovery on |
   | UniFi Network                   | Track clients. Leave out wired clients and Ubiquiti devices                                                               |
   | Fully Kiosk Browser, Mobile App | Default                                                                                                                   |
   | Home Assistant Cloud            | Link Google Assistant and turn on the cloudhook for the door buzzer. Give its new address to the callers                  |

4. Assign devices to areas, and set the device trackers of each person.
5. Set <https://home.luisbeu.de> as the internal URL in the companion app and the start URL in Fully Kiosk.
6. Turn off automatic local backups, or send them to Home Assistant Cloud only. Velero already copies the claim.
7. Check: a light switches from the dashboard, and Zigbee2MQTT resumed its network instead of forming a new one.

   ```sh
   kubectl -n home-assistant logs deploy/zigbee2mqtt | grep 'zigbee-herdsman started'
   ```

## Operations

**Bring paired devices over from an old `zigbee2mqtt-data`.**

Run this where `database.db`, `coordinator_backup.json`, and `state.json` are:

```sh
flux suspend helmrelease -n home-assistant home-assistant
kubectl -n home-assistant scale deploy/zigbee2mqtt --replicas=0
kubectl -n home-assistant run z2m-seed --image=busybox --restart=Never --overrides='{"spec":{"securityContext":{"runAsUser":1000,"runAsGroup":1000},"containers":[{"name":"z2m-seed","image":"busybox","command":["sleep","3600"],"volumeMounts":[{"name":"data","mountPath":"/data"}]}],"volumes":[{"name":"data","persistentVolumeClaim":{"claimName":"zigbee2mqtt-data"}}]}}'
kubectl -n home-assistant wait --for=condition=Ready pod/z2m-seed
for f in database.db coordinator_backup.json state.json; do kubectl -n home-assistant cp "$f" z2m-seed:/data/"$f"; done
kubectl -n home-assistant delete pod z2m-seed
kubectl -n home-assistant scale deploy/zigbee2mqtt --replicas=1
flux resume helmrelease -n home-assistant home-assistant
```

**Update a custom card or integration.**

Run `hpm add <repo>@<tag>` against `charts/home-assistant/files/home-assistant/hpm.json`.

## Gotchas

- `network-key` is a JSON array of 16 bytes.
- **Do not change** the network key, PAN ID, extended PAN ID, or channel. If they differ from the ConBee, the stick is rewritten and every paired device drops off.
- YAML config, dashboards, and Zigbee device names live in `charts/home-assistant/files/`. Renames made in the Zigbee2MQTT UI are overwritten at the next start.
- mDNS and SSDP discovery find nothing from the pod network. Add devices by address, each with a DHCP reservation.
- The first start needs GitHub to download the custom cards. Later starts keep the installed ones if GitHub is down.

[generic-cdi-plugin]: generic-cdi-plugin.md
[cloudnative-pg]: cloudnative-pg.md
[cert-manager]: cert-manager.md
[CloudNativePG]: cloudnative-pg.md
[Home Assistant]: https://www.home-assistant.io/docs/
[Zigbee2MQTT]: https://www.zigbee2mqtt.io/guide/getting-started/
[Mosquitto]: https://mosquitto.org/documentation/
