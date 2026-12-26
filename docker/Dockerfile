ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}

ARG TARGETARCH
ARG CHEZMOI_VERSION=2.75.0

COPY install.sh /tmp/install.sh
RUN DEBIAN_FRONTEND=noninteractive sh /tmp/install.sh \
    && rm -f /tmp/install.sh \
    && rm -rf /var/lib/apt/lists/* /var/cache/apk/*

RUN set -eu; \
    case "$TARGETARCH" in \
        386) arch=i386 ;; \
        arm) arch=armv6 ;; \
        *) arch="$TARGETARCH" ;; \
    esac; \
    release="https://github.com/twpayne/chezmoi/releases/download/v${CHEZMOI_VERSION}"; \
    archive="chezmoi_${CHEZMOI_VERSION}_linux_${arch}.tar.gz"; \
    cd /tmp; \
    curl -fsSLO "$release/$archive"; \
    curl -fsSL "$release/chezmoi_${CHEZMOI_VERSION}_checksums.txt" -o checksums.txt; \
    awk -v archive="$archive" '$2 == archive' checksums.txt | sha256sum -c -; \
    tar -xzf "$archive" -C /usr/local/bin chezmoi; \
    rm "$archive" checksums.txt

RUN if command -v apk >/dev/null 2>&1; then \
        adduser -D -s /bin/zsh tester; \
    else \
        useradd --create-home --user-group --shell /bin/zsh tester; \
    fi

ENV HOME=/home/tester LANG=C.UTF-8
COPY --chown=tester:tester .chezmoiroot /home/tester/.local/share/chezmoi/.chezmoiroot
COPY --chown=tester:tester home/ /home/tester/.local/share/chezmoi/home/
USER tester
WORKDIR /home/tester
CMD ["/bin/sh"]
