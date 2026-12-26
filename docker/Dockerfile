ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}

ARG CHEZMOI_VERSION=2.75.0

COPY install.sh /tmp/install.sh
RUN DEBIAN_FRONTEND=noninteractive sh /tmp/install.sh \
    && rm -f /tmp/install.sh \
    && rm -rf /var/lib/apt/lists/* /var/cache/apk/*

RUN installer=$(curl -fsSL https://get.chezmoi.io) \
    && sh -c "$installer" -- -b /usr/local/bin -t "v${CHEZMOI_VERSION}"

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
