# cert-manager

Issues the `*.luisbeu.de` certificate.

Reflector copies it into every namespace that serves an Ingress.

## Overview

|               |                                                             |
| ------------- | ----------------------------------------------------------- |
| URL           | None                                                        |
| Access        | Cluster                                                     |
| Sign-in       | None                                                        |
| Namespace     | `cert-manager`, and `kube-system` for Reflector             |
| Deployed by   | `platform/cert-manager`, `certs`, `platform/reflector.yaml` |
| Depends on    | The `luisbeu.de` zone in Cloudflare                         |
| Data          | None. The certificate is issued again                       |
| Backup        | None needed                                                 |
| Upstream docs | [cert-manager with Cloudflare], [Reflector]                 |

## Secrets

- `secrets/cloudflare-dns-01-token.enc.yaml`

## Setup

1. Only if the token is gone: create a custom token in Cloudflare under My Profile → API Tokens, with Zone Read and DNS Edit on `luisbeu.de`, and put it in the secret.
2. Check: the certificate is Ready.

   ```sh
   kubectl -n cert-manager get certificate
   ```

## Gotchas

- A new namespace with an Ingress has to be added to both reflector annotations in `certs/certificate.yaml`.

[cert-manager with Cloudflare]: https://cert-manager.io/docs/configuration/acme/dns01/cloudflare/
[Reflector]: https://github.com/emberstack/kubernetes-reflector
