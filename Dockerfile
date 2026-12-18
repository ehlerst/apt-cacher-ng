# syntax=docker/dockerfile:1

FROM debian:trixie-slim

# renovate: datasource=repology depName=debian_13/apt-cacher-ng versioning=deb
ARG APT_CACHER_NG_VERSION=3.7.5-1

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        apt-cacher-ng="${APT_CACHER_NG_VERSION}*" \
        ca-certificates; \
    apt-get purge -y --auto-remove; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*; \
    mkdir -p /var/cache/apt-cacher-ng /var/log/apt-cacher-ng /run/apt-cacher-ng; \
    chown -R apt-cacher-ng:apt-cacher-ng /var/cache/apt-cacher-ng /var/log/apt-cacher-ng /run/apt-cacher-ng; \
    chmod 0750 /var/cache/apt-cacher-ng /var/log/apt-cacher-ng /run/apt-cacher-ng

COPY zz_defaults.conf /etc/apt-cacher-ng/zz_defaults.conf
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

USER apt-cacher-ng

EXPOSE 3142/tcp

VOLUME ["/var/cache/apt-cacher-ng"]

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["bash", "-c", "exec 3<>/dev/tcp/127.0.0.1/3142 && printf 'GET /acng-report.html HTTP/1.0\\r\\n\\r\\n' >&3 && head -n 1 <&3 | grep -q '200 OK'"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
