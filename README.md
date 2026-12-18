# apt-cacher-ng (Hardened Multi-Arch Image)

Security-hardened, minimal **apt-cacher-ng** container built on `debian:trixie-slim` with pinned upstream package versions, published for `linux/amd64` and `linux/arm64` at `ehlers320/apt-cacher-ng`.

## Why this image?

- **Non-root by default:** Runs as `apt-cacher-ng` (UID `100` / GID `101`)—never runs `root` inside the container.
- **No startup `chmod -R` / `chown -R`:** Unlike legacy images (`sameersbn/apt-cacher-ng`), startup is instant and does not walk large cache trees.
- **Read-only rootfs & dropped capabilities:** Tested in CI with `--read-only`, `--cap-drop=ALL`, and `--security-opt=no-new-privileges:true`.
- **Sane defaults (`zz_defaults.conf`):** `ConnectProto: v4`, `PipelineDepth: 10`, `NetworkTimeout: 30`, `DlMaxRetries: 15`, `MaxStandbyConThreads: 32`.
- **Pinned & reproducible:** `APT_CACHER_NG_VERSION` is pinned to the upstream Debian package version and kept in sync via `renovate.json` and `scripts/update-upstream.sh`.

---

## TrueNAS SCALE (Docker / Custom App)

Prebuilt multi-arch images (`linux/amd64`, `linux/arm64`) are published to Docker Hub on every `v*` tag: `ehlers320/apt-cacher-ng:<version>`. Always pin an explicit version and SHA256 digest (never `:latest`).

On TrueNAS SCALE, create a dataset (e.g. `/mnt/storage/cache/apt` and `/mnt/storage/cache/apt-logs` owned by `100:101`), then go to **Apps → Discover Apps → Custom App → Install via YAML** and paste:

```yaml
services:
  apt-cacher-ng:
    image: ehlers320/apt-cacher-ng:3.7.5-1@sha256:330e908f0b6fb35c3bf831236da8cc71a4bb507f11fe3e6440560e24eb0f09db
    container_name: apt-cacher-ng
    restart: unless-stopped
    read_only: true
    cap_drop:
      - ALL
    security_opt:
      - no-new-privileges:true
    tmpfs:
      - /run/apt-cacher-ng:rw,noexec,nosuid,uid=100,gid=101
    ports:
      - "3142:3142"
    volumes:
      - /mnt/storage/cache/apt:/var/cache/apt-cacher-ng
      - /mnt/storage/cache/apt-logs:/var/log/apt-cacher-ng
```

### Host directory permissions (one-time setup)

Because the container runs as non-root UID `100` / GID `101` (`apt-cacher-ng`), ensure the mounted host directories are owned by `100:101`:

```bash
chown -R 100:101 /mnt/storage/cache/apt /mnt/storage/cache/apt-logs
```

*(If running on a remote host over NFS, mount `/mnt/nas/cache/apt` and run `chown -R 100:101` once from a host with `maproot=root`.)*

---

## Plain Docker / Compose

```bash
mkdir -p /srv/apt-cache/data /srv/apt-cache/logs
sudo chown -R 100:101 /srv/apt-cache

docker run -d \
  --name apt-cacher-ng \
  --restart unless-stopped \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges:true \
  --tmpfs /run/apt-cacher-ng:rw,noexec,nosuid,uid=100,gid=101 \
  -p 3142:3142 \
  -v /srv/apt-cache/data:/var/cache/apt-cacher-ng \
  -v /srv/apt-cache/logs:/var/log/apt-cacher-ng \
  ehlers320/apt-cacher-ng:3.7.5-1@sha256:330e908f0b6fb35c3bf831236da8cc71a4bb507f11fe3e6440560e24eb0f09db
```

---

## Overriding Configuration

Mount a `zzz_override.conf` file into `/etc/apt-cacher-ng/zzz_override.conf:ro` to override any directive in `zz_defaults.conf`:

```yaml
    volumes:
      - ./zzz_override.conf:/etc/apt-cacher-ng/zzz_override.conf:ro
```

---

## Client Setup (Debian / Ubuntu / Proxmox)

On each client machine, create `/etc/apt/apt.conf.d/00aptproxy`:

```
Acquire::http::Proxy "http://nas.k.net:3142";
```

---

## Keeping Versions in Sync

- **Automated (Renovate):** `renovate.json` tracks `debian:trixie-slim` digests, GitHub Actions, and `APT_CACHER_NG_VERSION` in `Dockerfile`.
- **Manual script:** Run `./scripts/update-upstream.sh` to query Debian `trixie` for the latest `apt-cacher-ng` version and update `Dockerfile`.
- **Release:** Tag and push (`git tag v3.7.5-1 && git push --tags`) to build and push multi-arch images + SBOM/provenance to Docker Hub (`DOCKER_TOKEN` secret required).
