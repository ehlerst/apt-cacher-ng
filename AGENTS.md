# Repository Guidelines (`ehlerst/apt-cacher-ng`)

## Image Pinning Policy (Required)
* **Never advise `:latest`:** Do **not** use `:latest` in `README.md` or any Docker Compose / TrueNAS SCALE YAML examples.
* **Always pin `<version>@sha256:<digest>`:** Every image reference in `README.md` must use an explicit version tag **and** immutable manifest digest, e.g.:
  ```yaml
  apt-cacher-ng:
    image: ehlers320/apt-cacher-ng:3.7.5-1@sha256:<digest>
  ```
* **Keep `README.md` in sync on release:** Whenever a new version is tagged/released to Docker Hub, fetch the published multi-arch manifest digest (`docker buildx imagetools inspect ehlers320/apt-cacher-ng:<version>` or registry v2 API) and update `README.md` to `<version>@sha256:<digest>`.

## Security & Build Policy
* Keep the container running as non-root (`apt-cacher-ng`, UID `100` / GID `101`).
* Never add recursive `chmod -R` or `chown -R` on `/var/cache/apt-cacher-ng` in `entrypoint.sh`.
* Keep `APT_CACHER_NG_VERSION` in `Dockerfile` pinned to an explicit Debian `trixie` package version.
