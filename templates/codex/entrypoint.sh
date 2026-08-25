#!/bin/bash
set -e
mkdir -p "$HOME"
chmod go-w "$HOME"

install -d -m 0700 "$HOME/.ssh"
touch "$HOME/.ssh/authorized_keys"
chmod 0600 "$HOME/.ssh/authorized_keys"
chown root:root "$HOME" "$HOME/.ssh" "$HOME/.ssh/authorized_keys"
while IFS= read -r public_key; do
    if [ -n "$public_key" ] && ! grep -qxF -- "$public_key" "$HOME/.ssh/authorized_keys"; then
        printf '%s\n' "$public_key" >> "$HOME/.ssh/authorized_keys"
    fi
done < /usr/local/share/codex/authorized_keys

# Keep the SSH host identity on the volume so clients do not see a new fingerprint after restart.
install -d -m 0700 /data/ssh
if [ ! -s /data/ssh/ssh_host_ed25519_key ]; then
    ssh-keygen -q -t ed25519 -N '' -f /data/ssh/ssh_host_ed25519_key
fi
mkdir -p /run/sshd
/usr/sbin/sshd -h /data/ssh/ssh_host_ed25519_key

cd "$HOME"
exec ttyd -p 7681 -W -c "admin:${ACCESS_PASSWORD:?ACCESS_PASSWORD is required}" bash
