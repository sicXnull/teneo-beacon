# Teneo Beacon CLI for linux/arm64.
# Official installer downloads teneo-beacon-arm64 from GitHub releases.
# https://github.com/TeneoProtocolAI/teneo-beacon-cli

ARG DEBIAN_IMAGE=debian:bookworm-slim

FROM --platform=linux/arm64 ${DEBIAN_IMAGE} AS fetch

ARG TENEO_VERSION=0.7.0
ARG TENEO_SHA256=a6c1a108e63505595bdca0d476ec7b81cbf6a355b8772696c63d75a8c773e591
ARG RELEASE_URL=https://github.com/TeneoProtocolAI/teneo-beacon-cli/releases/download/cli-v${TENEO_VERSION}

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates curl \
 && rm -rf /var/lib/apt/lists/* \
 && curl -sSL --fail "${RELEASE_URL}/teneo-beacon-arm64" -o /tmp/teneo-beacon \
 && echo "${TENEO_SHA256}  /tmp/teneo-beacon" | sha256sum -c - \
 && chmod 755 /tmp/teneo-beacon \
 && /tmp/teneo-beacon --version

FROM --platform=linux/arm64 ${DEBIAN_IMAGE}

ARG TENEO_VERSION=0.7.0

LABEL org.opencontainers.image.title="teneo-beacon" \
      org.opencontainers.image.description="Teneo Beacon CLI (linux/arm64)" \
      org.opencontainers.image.source="https://github.com/TeneoProtocolAI/teneo-beacon-cli" \
      org.opencontainers.image.version="${TENEO_VERSION}"

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates tzdata \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 10001 teneo \
 && useradd --system --uid 10001 --gid teneo --home-dir /data --shell /usr/sbin/nologin teneo \
 && mkdir -p /data \
 && chown teneo:teneo /data

COPY --from=fetch /tmp/teneo-beacon /usr/local/bin/teneo-beacon
COPY entrypoint.sh /usr/local/bin/teneo-beacon-entrypoint

RUN chmod 755 /usr/local/bin/teneo-beacon /usr/local/bin/teneo-beacon-entrypoint

ENV HOME=/data \
    TENEO_BEACON_HOME=/data \
    TENEO_BEACON_CONFIG_DIR=/data/.teneo-beacon \
    TENEO_MACHINE_ID_FILE=/data/machine-id \
    NO_COLOR=1

VOLUME ["/data"]
USER teneo
WORKDIR /data

ENTRYPOINT ["/usr/local/bin/teneo-beacon-entrypoint"]
CMD ["--quiet"]
