# jellyfin

The library is on the ZFS pool through StorageClass `raid` (see [local-path-raid](local-path-raid.md)). Users, libraries, and metadata are in the config claim on the NVMe.

[velero](velero.md) excludes the namespace.

## Flux

Flux applies `apps/jellyfin.yaml` in namespace `jellyfin`, from `charts/jellyfin`. TLS is the reflected certificate. The host is a Blocky mapping in `dns/blocky.yaml` and has no tunnel route. Its network policy admits only Traefik, so a route added in the Cloudflare dashboard would not connect either.

The media claim is mounted read-only, so Jellyfin cannot delete or rewrite files. Add media on the host:

```sh
cp -r <files> /mnemosyne/k8s/jellyfin/jellyfin-media/
```

The directory is mode 0777. Jellyfin runs as uid 1000 and needs read access only. In Jellyfin, a library folder is a path under `/media`.

Transcoding runs on the GPU through NVENC and NVDEC. The pod holds one of the two `nvidia.com/gpu-all` slots from [generic-cdi-plugin](generic-cdi-plugin.md). A transcode needs a few hundred MiB of video memory. When Ollama has filled the card, a transcode fails instead of falling back to the CPU. The cache is an `emptyDir`, so transcodes do not outlive the pod.

## Sign-in

Jellyfin uses its own accounts. Jellyfin 12 has no OpenID Connect, and the SSO plugin built for 10.11 does not load on 12.

## Rebuild

1. The pool is imported and StorageClass `raid` exists. See [local-path-raid](local-path-raid.md).
2. The reflected TLS secret is in this namespace.
3. Reconcile and wait until both claims are Bound.
4. Open the host and run the setup wizard: create the admin account and add the libraries from `/media`.
5. Under **Dashboard → Playback → Transcoding**, set hardware acceleration to **NVIDIA NVENC**. Turn on hardware decoding for H264, HEVC, HEVC 10bit, VP9, and AV1, and turn on hardware encoding. The setting lives in the config claim, so it is set again after a lost claim.

## Check

HelmRelease `jellyfin` is Ready, and the host shows the Jellyfin sign-in page on the LAN. `/mnemosyne/k8s/jellyfin/jellyfin-media` exists on the host. While a client plays a transcoded stream, the host shows an encoder session:

```sh
nvidia-smi --query-gpu=encoder.stats.sessionCount --format=csv
```

## Restore

Nothing to restore. On a lost config claim, run the setup wizard again, point the libraries at `/media`, and set the transcoding of Rebuild step 5. The media stays on the pool. A recreated media claim finds the same directory.
