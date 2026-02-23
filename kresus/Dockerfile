ARG BUILD_FROM
ARG BUILD_VERSION
FROM $BUILD_FROM

# Labels
LABEL \
    org.opencontainers.image.title="Kresus" \
    org.opencontainers.image.description="Open source self-hosted personal finance manager" \
    org.opencontainers.image.url="https://kresus.org" \
    org.opencontainers.image.source="https://github.com/kresusapp/kresus" \
    org.opencontainers.image.version="${BUILD_VERSION}" \
    io.hass.version="${BUILD_VERSION}" \
    io.hass.type="addon" \
    io.hass.arch="aarch64|amd64|armv7"

# Install Node.js 20 LTS, Python3, and runtime dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        jq \
        python3 \
        python3-pip \
        git \
        gnupg \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g kresus \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Copy startup script
COPY run.sh /run.sh
RUN chmod a+x /run.sh

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s \
    CMD curl -f http://localhost:9876/ || exit 1

CMD [ "/run.sh" ]
