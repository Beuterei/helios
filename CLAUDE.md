# Helios

Flux GitOps for a single-node k3s cluster. The host (k3s, NVIDIA, ZFS, UPS) is configured in the separate `nixos-config` repo. This repo is public.

## Hard rules

- Never run `git commit`, `git add`, `git push`, or any other git write. The user does that.
- Never print, log, or write a decrypted secret value, including in chat. Plaintext never goes into a tracked file.
- Never edit `clusters/helios/flux-system/`. `flux bootstrap` generates it.
- Keep access as tight as the service allows, and put services behind the oauth2-proxy gate. A skipped measure needs a documented reason. See `.claude/rules/security.md`.
- Change the cluster through manifests in this repo. Use `kubectl` and `flux` to read state, and ask before running a command that changes it.

## Where things are

- `README.md`: service list, layout and Flux layers, rebuild from zero. Read its Layout table before you add or move a manifest.
- `docs/<service>.md`: one per service, all built from `docs/_template.md`.
- `TECHDEBT.md`: known gaps that are not fixed yet.
- `.claude/rules/`: conventions that load when you touch a matching file.

## Keep in step

Make these edits in the same change:

| When you                                       | Also update                                                                                                    |
| ---------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| Add or remove a service                        | `docs/<service>.md`, README Services table, `renovate.json`                                                    |
| Add, move, or remove a Flux layer or directory | README Layout table, `build` and `diff` in `Taskfile.yml`                                                      |
| Add or remove a local chart                    | `helm template` line in `build` in `Taskfile.yml`                                                              |
| Add a host name                                | `mapping` and `allowedDomains` in `dns/blocky.yaml`                                                            |
| Serve an Ingress from a new namespace          | Both reflector annotations in `certs/certificate.yaml`                                                         |
| Add or rename a secret or secret key           | Every reference to it, `secrets/kustomization.yaml`, the file list in the service doc if the file name changed |
| Find, postpone, or fix a gap                   | `TECHDEBT.md`                                                                                                  |
| Change a manual setup step, sign-in, or backup | The service doc                                                                                                |

Image tags, chart versions, and resource limits need no docs change.

## Verify

- `task build` renders every layer and chart except `local-path-raid`. It needs `flux-local`, `shellcheck`, `helm`, and `kustomize`.
- `kustomize build <path> | grep '^kind:'` shows whether a layer holds only the kinds the README allows.
- `task diff` compares the working tree with the cluster. It is read-only.
