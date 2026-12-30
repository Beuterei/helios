---
paths:
  - "**/*.{yaml,yml,tpl,sh,conf,js}"
  - "charts/**/acl"
  - ".sops.yaml"
---

# Comments

The default is no comment. Write one only where a careful reader would stumble: they would ask "why?", or change the line and break something.

## Worth a comment

| Kind       | Example                                                      |
| ---------- | ------------------------------------------------------------ |
| Trap       | `# Immutable: delete the StorageClass before changing this.` |
| Odd value  | `# Hetzner rejects the AWS checksum trailers.`               |
| Workaround | `# The chart omits clusterIP on LoadBalancer Services.`      |
| Hidden tie | `# Must match the forward target in the CoreDNS override.`   |
| Unit       | `# Minutes.`                                                 |
| Pending    | `# TODO: drop the digest pin once a release ships the fix.`  |

## Not worth a comment

| Kind                          | Example                                         |
| ----------------------------- | ----------------------------------------------- |
| Repeats the code              | `# Sign-in is Pocket ID.`                       |
| Lists what a secret holds     | `# The SOPS secret holds the client secret.`    |
| Says what is not there        | `# LAN only, no tunnel route.`                  |
| Explains the tool             | `# Velero is a backup tool that ...`            |
| History, or the user's prompt | `# Changed to 8h because the old value failed.` |

## Form

- One line, one fact, about 80 characters. A second line only if the trap needs it. Never a third.
- Give the reason, not the mechanism. "Hetzner rejects the trailers", not how the SDK computes them.
- Plain words, present tense, full sentence with a period.
- Put it directly above the line it explains, not at the top of the file. A file header is only for a fact about the whole file.
- Say it once, at the place where someone would make the mistake.
- Name things, not repo paths: "the CoreDNS override".
- If a better key or file name would make the comment unnecessary, rename instead.

## Test

Delete the comment in your head. If nobody would be confused or break anything, leave it deleted.

## Leave alone

Tool directives such as `shellcheck` and Renovate hints, generated files, and comments inside `secrets/*.enc.yaml`.
