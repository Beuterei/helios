# isponsorblocktv

Skips sponsor segments in the YouTube app on the TV.

## Overview

|               |                                                       |
| ------------- | ----------------------------------------------------- |
| URL           | None                                                  |
| Access        | Outbound to the TV and the internet                   |
| Sign-in       | None                                                  |
| Namespace     | `isponsorblocktv`                                     |
| Deployed by   | `apps/isponsorblocktv.yaml`, `charts/isponsorblocktv` |
| Depends on    | The TV on the LAN                                     |
| Data          | None                                                  |
| Backup        | None needed                                           |
| Upstream docs | [iSponsorBlockTV]                                     |

## Secrets

- `secrets/isponsorblocktv.enc.yaml`

## Setup

1. Only for a new TV or a lost ID: run the [upstream setup tool](https://github.com/dmunozv04/iSponsorBlockTV/wiki/Installation) to pair the TV, then copy `screen_id` from the `config.json` it writes into the secret.
2. Check: the log shows the TV connected.

   ```sh
   kubectl -n isponsorblocktv logs deploy/isponsorblocktv -c isponsorblocktv --tail=50
   ```

[iSponsorBlockTV]: https://github.com/dmunozv04/iSponsorBlockTV/wiki
