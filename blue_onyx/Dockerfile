# The official Blue Onyx 0.9.0 image is based on Debian 13, but the ONNX Runtime
# library it ships needs glibc 2.43. Ubuntu 26.04 has it.
FROM ubuntu:26.04

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG BLUE_ONYX_VERSION=0.9.0
ARG BLUE_ONYX_SHA256=25b105cd7064034cd09bff6b1cf7a1c08df5fae91f506dcc878e8d2e6218e3a3
ARG BUILD_VERSION=dev

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl jq libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --no-create-home --shell /usr/sbin/nologin blueonyx \
    && curl -fsSL --retry 3 -o /tmp/blue-onyx.tar.gz \
        "https://github.com/xnorpx/blue-onyx/releases/download/${BLUE_ONYX_VERSION}/blue_onyx-${BLUE_ONYX_VERSION}-linux.tar.gz" \
    && echo "${BLUE_ONYX_SHA256}  /tmp/blue-onyx.tar.gz" | sha256sum -c - \
    && mkdir -p /opt/blue-onyx \
    && tar -xzf /tmp/blue-onyx.tar.gz -C /opt/blue-onyx --strip-components=1 --no-same-owner \
        "blue_onyx-${BLUE_ONYX_VERSION}-linux/blue_onyx" \
        "blue_onyx-${BLUE_ONYX_VERSION}-linux/libonnxruntime.so" \
    && rm /tmp/blue-onyx.tar.gz \
    && ldd /opt/blue-onyx/blue_onyx /opt/blue-onyx/libonnxruntime.so > /tmp/ldd 2>&1 \
    && ! grep "not found" /tmp/ldd \
    && rm /tmp/ldd

COPY rootfs /
RUN chmod 0755 /usr/local/bin/blue-onyx-app

EXPOSE 32168

# Blue Onyx closes cleanly only on SIGINT. With the default signal Home Assistant
# would show the stopped app as failed.
STOPSIGNAL SIGINT

# The first start also downloads the model, so a slow line gets ten minutes.
HEALTHCHECK --start-period=10m --start-interval=5s --interval=60s --timeout=10s --retries=3 \
    CMD curl -fsS -o /dev/null http://127.0.0.1:32168/ || exit 1

LABEL \
    io.hass.version="${BUILD_VERSION}" \
    io.hass.type="app" \
    io.hass.arch="amd64" \
    org.opencontainers.image.title="Blue Onyx for Home Assistant" \
    org.opencontainers.image.source="https://github.com/dario81/blue-onyx-app" \
    org.opencontainers.image.licenses="MIT"

CMD ["/usr/local/bin/blue-onyx-app"]
