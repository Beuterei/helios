# bentopdf

PDF toolkit for the LAN: merge and reorder pages, fill forms, and sign. The browser does the work, so files are not uploaded to the cluster and the service has no accounts, claim, or database. Some tools, such as merge, load extra code from a public CDN, so the browser needs internet access for them.

## Flux

Flux applies `apps/bentopdf.yaml` in namespace `bentopdf`, from `charts/bentopdf`. TLS is the reflected certificate. The host is a Blocky mapping in `dns/blocky.yaml` and has no tunnel route, because anyone who reaches it can use it.

## Rebuild

Reconcile. Nothing is stored outside git.

## Check

HelmRelease `bentopdf` is Ready, and the host shows the tool list on the LAN.

**Sign PDF** places a drawn, typed, or uploaded signature. **Digital Signature** signs with a certificate file, so that the reader can detect later changes.
