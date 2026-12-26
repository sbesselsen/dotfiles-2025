ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE}

ENV LANG=C.UTF-8 PATH="/root/.local/bin:$PATH"
WORKDIR /root/.local/share/chezmoi
COPY install.sh setup.sh .chezmoiroot ./
COPY home/ home/

RUN DEBIAN_FRONTEND=noninteractive ./setup.sh \
    && rm -rf /var/lib/apt/lists/* /var/cache/apk/*

WORKDIR /root
CMD ["/bin/zsh"]
