# generic-cdi-plugin

Lets pods request the GPU and the ConBee Zigbee stick as resources, without running privileged.

## Overview

|               |                                                                  |
| ------------- | ---------------------------------------------------------------- |
| URL           | None                                                             |
| Access        | Node                                                             |
| Sign-in       | None                                                             |
| Namespace     | `kube-system`                                                    |
| Deployed by   | `platform/generic-cdi-plugin*.yaml`, `charts/generic-cdi-plugin` |
| Depends on    | CDI specs that `nixos-config` writes on the host                 |
| Data          | None                                                             |
| Backup        | None needed                                                      |
| Upstream docs | [generic-cdi-plugin]                                             |

| Resource                   | CDI spec on the host                         | Written by                         | Used by              |
| -------------------------- | -------------------------------------------- | ---------------------------------- | -------------------- |
| `nvidia.com/gpu-all`       | `/var/run/cdi/nvidia-container-toolkit.json` | nvidia-container-toolkit           | [ollama], [jellyfin] |
| `luisbeu.de/zigbee-conbee` | `/var/run/cdi/zigbee.json`                   | udev rule in `machines/helios.nix` | [home-assistant]     |

## Setup

1. Plug in the ConBee and confirm that both spec files exist on the host.
2. Check: the node lists both resources.

   ```sh
   kubectl get node -o jsonpath='{.items[0].status.allocatable}'
   ```

## Gotchas

- There are two GPU slots. Ollama and Jellyfin take one each, so a third GPU pod stays Pending.
- The udev rule matches the serial number of the stick. A replacement stick needs a change in `nixos-config`.

[generic-cdi-plugin]: https://github.com/OlfillasOdikno/generic-cdi-plugin
[ollama]: ollama.md
[jellyfin]: jellyfin.md
[home-assistant]: home-assistant.md
