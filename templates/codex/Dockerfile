# Base pinned by digest (multi-arch OCI index: linux/amd64 + linux/arm64): tags float.
FROM node:24-bookworm-slim@sha256:3638d9a6fe4030bd716be989438248074489337ba3275657f93595428be4fc03

RUN apt-get update && apt-get install -y --no-install-recommends \
        bash git ca-certificates curl openssh-server ripgrep procps \
    && sed -i -E 's|^(root:[^:]*:[^:]*:[^:]*:[^:]*:)[^:]*:|\1/data/home:|' /etc/passwd \
    && test "$(getent passwd root | cut -d: -f6)" = /data/home \
    && rm -rf /var/lib/apt/lists/*

# SSH is key-only. The root account uses the same persistent home as the browser terminal, and the
# entrypoint installs this public key without replacing any keys added later on the volume.
RUN install -d -m 0755 /usr/local/share/codex /etc/ssh/sshd_config.d \
    && printf '%s\n' \
        'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDcwqvufLs6I/30FIf2Nrmm3eK99FSnGPeRSvfs9IlWk icbd@M1P16' \
        > /usr/local/share/codex/authorized_keys \
    && chmod 0444 /usr/local/share/codex/authorized_keys \
    && printf '%s\n' \
        'PermitRootLogin prohibit-password' \
        'PasswordAuthentication no' \
        'KbdInteractiveAuthentication no' \
        'PubkeyAuthentication yes' \
        'AuthorizedKeysFile .ssh/authorized_keys' \
        > /etc/ssh/sshd_config.d/codex.conf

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
