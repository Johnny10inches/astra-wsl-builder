ARG BASE_IMAGE
FROM ${BASE_IMAGE}

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    LANGUAGE=C.UTF-8

ARG VERSION
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        bash \
        bash-completion \
        sudo \
        adduser \
        passwd \
        ca-certificates \
        locales \
        tzdata \
        less \
        nano \
        procps \
        iproute2 \
        iputils-ping \
        curl && \
    locale-gen en_US.UTF-8 C.UTF-8 && \
    update-locale LANG=C.UTF-8 LC_ALL=C.UTF-8 && \
    printf '#!/bin/sh\nexit 0\n' > /usr/local/bin/pdpl-file && \
    chmod +x /usr/local/bin/pdpl-file && \
    ln -s /usr/local/bin/pdpl-file /usr/bin/pdpl-file && \
    rm -rf /var/lib/apt/lists/* && \
    install -d -m 0755 /var/lib/apt/lists/partial

COPY common/rootfs/ /
COPY astra${VERSION}/rootfs/ /
COPY astra${VERSION}/astra${VERSION}.ico /usr/lib/wsl/astra.ico

RUN rm -f /etc/apt/apt.conf.d/docker-clean && \
    chmod 0755 /etc/oobe.sh && \
    chmod 0644 /etc/wsl.conf /etc/wsl-distribution.conf && \
    chown root:root /etc/oobe.sh /etc/wsl.conf /etc/wsl-distribution.conf && \
    chmod 0644 /usr/lib/wsl/astra.ico && \
    chown root:root /usr/lib/wsl/astra.ico && \
    usermod -s /bin/bash root