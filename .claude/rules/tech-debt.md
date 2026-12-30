# Tech debt

`TECHDEBT.md` lists every known gap that is not fixed yet. It must match the repo after each change.

- **You find a gap** outside the current task, or the user postpones a fix: add a row, and tell the user.
- **You fix a gap:** delete its row in the same change. If only a part is fixed, shorten the row to what is left.
- **You add or remove a service, policy, or tool:** check the rows that name it.
- **Before you add a row:** confirm the gap in the manifests, and look for an existing row to extend.

A row says what is wrong, where, and what to do. No dates, no history, no done list.

Not in the file:

- Exceptions with a concrete reason. They go under `## Security exceptions` in the service doc.
- Bugs that the current task should fix.
- Secret values, or steps to exploit a gap. The repo is public.
