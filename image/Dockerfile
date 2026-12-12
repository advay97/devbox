FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04
ARG TARGETARCH
ARG INSTALL_AZURE=true

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      jq unzip zip curl wget ca-certificates gnupg git tmux htop \
      dnsutils iputils-ping mtr-tiny nmap tcpdump socat traceroute \
      make gcc python3-pip python3-venv pipx \
    && rm -rf /var/lib/apt/lists/*

COPY install-tools.sh /tmp/install-tools.sh
RUN INSTALL_AZURE="${INSTALL_AZURE}" TARGETARCH="${TARGETARCH}" bash /tmp/install-tools.sh && rm /tmp/install-tools.sh

USER vscode
