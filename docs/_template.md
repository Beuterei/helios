<!-- Rules: .claude/rules/docs.md. Keep every overview row and use None where nothing applies. -->

# <service>

<One sentence: what this is used for here.>

## Overview

|               |                                            |
| ------------- | ------------------------------------------ |
| URL           | <https://host, or None>                    |
| Access        | <Cluster, LAN, or LAN and internet>        |
| Sign-in       | <Pocket ID groups, own accounts, or None>  |
| Namespace     | `<namespace>`                              |
| Deployed by   | `apps/<name>.yaml`, `charts/<name>`        |
| Depends on    | <[service] links, host prerequisites>      |
| Data          | <claims and databases, and what they hold> |
| Backup        | <Velero, CloudNativePG, or None and why>   |
| Upstream docs | [<tool>]                                   |

## Secrets

- `secrets/<name>.enc.yaml`

## Security exceptions

| Skipped                | Why                  | Instead            |
| ---------------------- | -------------------- | ------------------ |
| <rule that is not met> | <the concrete limit> | <what protects it> |

## Setup

<Steps on an empty server, after Flux has applied the repo. If there are none: "None. Flux does everything.">

1. <Manual step>
2. Check: <what proves that it works>

## Operations

<Recurring or emergency tasks that are specific to this setup.>

## Gotchas

- <One line: a surprise that the manifests do not show.>

[<tool>]: <https://link to its docs>
