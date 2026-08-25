# Ubuntu 24.04 LTS base pinned by multi-platform OCI index digest: tags float.
FROM ubuntu:24.04@sha256:33ceb71981b602c1a7443a53469e4dba065f7503eab3078a2d7a57a2ab987517

LABEL org.opencontainers.image.source="https://github.com/bettercbd/insta-oss-fork"

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bash git ca-certificates curl ripgrep procps nodejs npm openssh-server \
    && rm -rf /var/lib/apt/lists/*

# SSH is key-only and runs as the unprivileged ubuntu user. Host keys are generated on first boot
# under /data so clients do not see a new server identity after every container replacement.
RUN if id -u ubuntu >/dev/null 2>&1; then \
        usermod --home /data/home --shell /bin/bash ubuntu; \
    else \
        useradd --home-dir /data/home --shell /bin/bash ubuntu; \
    fi \
    && passwd -d ubuntu \
    && mkdir -p /data/home /run/sshd \
    && printf '%s\n' \
        'Port 22' \
        'ListenAddress 0.0.0.0' \
        'ListenAddress ::' \
        'HostKey /data/ssh/ssh_host_ed25519_key' \
        'HostKey /data/ssh/ssh_host_rsa_key' \
        'PermitRootLogin no' \
        'PasswordAuthentication no' \
        'KbdInteractiveAuthentication no' \
        'PubkeyAuthentication yes' \
        'AuthorizedKeysFile /data/home/.ssh/authorized_keys' \
        'AllowUsers ubuntu' \
        'UsePAM no' \
        'X11Forwarding no' \
        'AllowTcpForwarding yes' \
        > /etc/ssh/sshd_config

# ttyd: browser terminal over HTTPS (same approach as Railway's pi template)
ARG TTYD_VERSION=1.7.7
# Pinned checksums of the ttyd 1.7.7 release binaries: a tampered or swapped asset fails the build.
ARG TTYD_SHA256_X86_64=8a217c968aba172e0dbf3f34447218dc015bc4d5e59bf51db2f2cd12b7be4f55
ARG TTYD_SHA256_AARCH64=b38acadd89d1d396a0f5649aa52c539edbad07f4bc7348b27b4f4b7219dd4165
RUN arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) ttyd_arch=x86_64;  ttyd_sha="$TTYD_SHA256_X86_64" ;; \
        arm64) ttyd_arch=aarch64; ttyd_sha="$TTYD_SHA256_AARCH64" ;; \
        *)     echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/tsl0922/ttyd/releases/download/${TTYD_VERSION}/ttyd.${ttyd_arch}" \
        -o /usr/local/bin/ttyd \
    && echo "${ttyd_sha}  /usr/local/bin/ttyd" | sha256sum -c - \
    && chmod +x /usr/local/bin/ttyd

# upstream pin: keep in sync with insta.template.yaml (upstream.pinned)
RUN npm install -g @openai/codex@0.148.0

ENV HOME=/data/home
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
EXPOSE 22 7681
CMD ["/entrypoint.sh"]
