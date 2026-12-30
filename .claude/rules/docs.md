---
paths:
  - "README.md"
  - "docs/**/*.md"
---

# Docs

A service doc answers three questions: what is this here, how is it wired up, and what do I do by hand to get it back on an empty server. It is not a manual for the upstream tool.

## The test for every sentence

Keep it only if it is specific to this setup **and** the manifests do not show it. Otherwise delete it, or link upstream.

| Write                                                    | Do not write                      |
| -------------------------------------------------------- | --------------------------------- |
| "The media claim is read-only, so add files on the host" | What a feature of the app does    |
| "Create client `grafana` with this callback URL"         | How the app works internally      |
| "Zigbee devices drop off if the network key changes"     | A tour of the YAML                |
| A link to the upstream docs                              | A paraphrase of the upstream docs |

## Service doc

- Copy `docs/_template.md`. Keep its headings, their order, and every row of the overview table.
- `Overview` and `Setup` are always there. Drop `Secrets`, `Security exceptions`, `Operations`, or `Gotchas` when empty.
- One file per service. A helper that serves one service is covered in that service's doc.
- `Setup` assumes no data and no backup: empty claims, empty databases, encrypted secrets still in git. Number the steps, and end with one that proves it works. If Flux does everything, say so in one line.
- `Secrets` is a plain list of file names. No keys and no values. If a value has to be created by hand, the Setup step that needs it says how.
- `Security exceptions` lists each measure from `.claude/rules/security.md` that is skipped, the reason, and what protects the service instead.
- Restore procedures live only in `docs/velero.md` and `docs/cloudnative-pg.md`. Pocket ID clients live only in `docs/pocket-id.md`. Link to them.

## Style

- Tables for facts, numbered steps for procedures, one-line bullets for gotchas. No paragraphs longer than two sentences.
- Describe the setup as it is now. No history.
- What the user says in a prompt is an instruction to you, not content for the docs. "Don't route this through the tunnel" changes the manifests and adds no sentence about it.
- Host names, claim names, and commands are welcome. Versions, sizes, schedules, and IP addresses stay in the manifests.
- Link to the upstream guide for a step instead of repeating it.
- Every line break in the source is a line break in the preview. Keep a paragraph or list item on one source line, and separate paragraphs with a blank line.
- Align table columns with spaces, so tables read well in the source. `nix run nixpkgs#prettier -- --write <file>` does it.
- Keep cells short, because the longest one sets the width. In a table, name repo files as code (`apps/norish.yaml`) and use reference links (`[pocket-id]`, with `[pocket-id]: pocket-id.md` at the end of the file).
