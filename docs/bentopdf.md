# bentopdf

PDF toolkit for the LAN.

## Overview

|               |                                         |
| ------------- | --------------------------------------- |
| URL           | <https://pdf.luisbeu.de>                |
| Access        | LAN                                     |
| Sign-in       | None                                    |
| Namespace     | `bentopdf`                              |
| Deployed by   | `apps/bentopdf.yaml`, `charts/bentopdf` |
| Depends on    | [cert-manager], [blocky]                |
| Data          | None. Files stay in the browser         |
| Backup        | None needed                             |
| Upstream docs | [BentoPDF]                              |

## Setup

None. Flux does everything.

## Gotchas

- Some tools load code from a public CDN, so the browser needs internet access.

[cert-manager]: cert-manager.md
[blocky]: blocky.md
[BentoPDF]: https://github.com/alam00000/bentopdf
