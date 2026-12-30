# Tech debt

Known gaps between this repo and its own rules in `.claude/rules/`.

## Security

### Sign-in

| Gap                                                      | Where                     | To do                                             |
| -------------------------------------------------------- | ------------------------- | ------------------------------------------------- |
| BentoPDF has no sign-in                                  | `charts/bentopdf`         | Put it behind the gate                            |
| Zigbee2MQTT asks only for a shared token                 | `charts/home-assistant`   | Put it behind the gate                            |
| Grafana signs in with Pocket ID itself, without the gate | `monitoring/grafana.yaml` | Put it behind the gate, or document the exception |

### Network policies

| Gap                                                       | Where                                                                                 | To do                                        |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------- | -------------------------------------------- |
| No `default-deny-ingress`                                 | Namespaces `network`, `velero`, `cert-manager`, `cnpg-system`, `kube-system`          | Allow the needed callers, then deny the rest |
| No egress policy                                          | `ai`, `paperless`, `pocket-id`, `jellyfin`, `bentopdf`, `monitoring`, all three gates | One policy per workload                      |
| No egress policy for Blocky                               | `dns`                                                                                 | Allow only its upstreams                     |
| `allow-same-namespace` lets any pod there bypass the gate | `ai`, `paperless`, `norish`, `pocket-id`, `home-assistant`, `monitoring`              | One rule per connection                      |
| Egress to the whole namespace on any port                 | `norish-egress`, `obscura-egress`, `home-assistant-egress`                            | Name the pods and ports                      |
| Egress to the whole LAN on any port                       | `isponsorblocktv-egress`                                                              | Name the TV address and port                 |
| Peers selected without a pod label                        | `ollama-from-apps`, `postgres-from-cnpg` in four charts                               | Add the pod label                            |

### Pods

Images that start as root may need extra work before they can run as another user.

| Missing                                                                       | Where                                                                                                    |
| ----------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `runAsNonRoot`, read-only root, no privilege escalation, dropped capabilities | Home Assistant, Norish, Obscura, both Valkeys, Paperless, Gotenberg, Tika, Pocket ID, Ollama, Open WebUI |
| The same, plus `seccompProfile` and no service account token                  | Blocky, cloudflared, generic-cdi-plugin                                                                  |
| The same, plus `seccompProfile`                                               | Velero                                                                                                   |
| Read-only root, no privilege escalation, dropped capabilities                 | Paperless WebDAV, Reloader                                                                               |
| Read-only root                                                                | Jellyfin, Zigbee2MQTT                                                                                    |
| No privilege escalation, `seccompProfile`                                     | Reflector                                                                                                |
| `seccompProfile`                                                              | Grafana Operator                                                                                         |
| No service account token                                                      | Ollama                                                                                                   |

## Tooling

| Gap                                                                               | Where                                         | To do                                         |
| --------------------------------------------------------------------------------- | --------------------------------------------- | --------------------------------------------- |
| `flux-local` is deprecated                                                        | `Taskfile.yml`, `.github/workflows/build.yml` | Move to [flate]                               |
| `task build` skips `local-path-raid`, because `flux-local` cannot fetch its chart | `Taskfile.yml`                                | Remove the exclusion with the move to [flate] |
| A failed Flux sync sends no alert                                                 | `clusters/helios`                             | Add a Flux Provider and Alert for Telegram    |

## Comments

These break `.claude/rules/comments.md`, but changing them restarts the pod.

Fix them together with the next real change to the file.

| Restarts                               | Where                                                                             |
| -------------------------------------- | --------------------------------------------------------------------------------- |
| Blocky, so DNS for the LAN             | `config` in `dns/blocky.yaml`                                                     |
| Home Assistant, Zigbee2MQTT, Mosquitto | `charts/home-assistant/files`, `charts/home-assistant/templates/configmap-*.yaml` |

[flate]: https://github.com/home-operations/flate
