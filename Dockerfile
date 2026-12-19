FROM --platform=$BUILDPLATFORM ghcr.io/actions/actions-runner:2.339.1@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f
USER root

RUN apt update -y && \
  apt-get upgrade -y && \
  apt install -y \
    git-core \
    rsync \
    curl \
    zip \
    libatomic1 \
    build-essential && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# renovate: datasource=github-releases depName=cli/cli
ENV GH_VERSION=2.106.0

# renovate: datasource=github-releases depName=itchyny/gojq
ENV JQ_VERSION=0.12.20

ARG TARGETARCH
RUN case "${TARGETARCH}" in \
    'amd64') \
      curl -sSLo /tmp/gh.deb https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_amd64.deb; \
      dpkg -i /tmp/gh.deb; \
      rm -f /tmp/gh.deb; \
      curl -sSLo - https://github.com/itchyny/gojq/releases/download/v${JQ_VERSION}/gojq_v${JQ_VERSION}_linux_amd64.tar.gz \
        | tar xz -C /usr/bin --strip-components=1 gojq_v${JQ_VERSION}_linux_amd64/gojq; \
      ;; \
    'arm64') \
      curl -sSLo /tmp/gh.deb https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_arm64.deb; \
      dpkg -i /tmp/gh.deb; \
      rm -f /tmp/gh.deb; \
      curl -sSLo - https://github.com/itchyny/gojq/releases/download/v${JQ_VERSION}/gojq_v${JQ_VERSION}_linux_arm64.tar.gz \
        | tar xz -C /usr/bin --strip-components=1 gojq_v${JQ_VERSION}_linux_arm64/gojq; \
      ;; \
    *) echo >&2 "error: unsupported architecture '${TARGETARCH}'"; exit 1 ;; \
  esac

USER runner
