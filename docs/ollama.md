# ollama

Runs the language models for Open WebUI, Paperless, and Norish on the GPU.

## Overview

|               |                                                  |
| ------------- | ------------------------------------------------ |
| URL           | None. `ollama.ai.svc.cluster.local:11434`        |
| Access        | Namespaces `ai`, `paperless`, and `norish`       |
| Sign-in       | None                                             |
| Namespace     | `ai`                                             |
| Deployed by   | `apps/ollama.yaml`, `apps/ai-networkpolicy.yaml` |
| Depends on    | [generic-cdi-plugin] for the GPU                 |
| Data          | `ollama` (models)                                |
| Backup        | None. The models are pulled again                |
| Upstream docs | [Ollama], [Helm chart]                           |

## Setup

1. Wait for the model downloads. The HelmRelease is Ready before they finish.
2. Check: every model in `apps/ollama.yaml` is listed.

   ```sh
   kubectl -n ai exec deploy/ollama -- ollama list
   ```

## Gotchas

- Before you remove a model, check who uses it: `charts/paperless/values.yaml`, `charts/norish/values.yaml`, and `apps/open-webui.yaml`.

[generic-cdi-plugin]: generic-cdi-plugin.md
[Ollama]: https://docs.ollama.com/
[Helm chart]: https://github.com/otwld/ollama-helm
