#!/bin/bash
set -e

mkdir -p "$HOME/.ssh" /data/ssh /run/sshd
printf '%s\n' "${SSH_PUBLIC_KEY:?SSH_PUBLIC_KEY is required}" > "$HOME/.ssh/authorized_keys"
chmod 700 "$HOME/.ssh"
chmod 600 "$HOME/.ssh/authorized_keys"
chown -R ubuntu:ubuntu "$HOME"
ssh-keygen -l -f "$HOME/.ssh/authorized_keys" >/dev/null

if [ ! -f /data/ssh/ssh_host_ed25519_key ]; then
  ssh-keygen -q -t ed25519 -N '' -f /data/ssh/ssh_host_ed25519_key
fi
if [ ! -f /data/ssh/ssh_host_rsa_key ]; then
  ssh-keygen -q -t rsa -b 3072 -N '' -f /data/ssh/ssh_host_rsa_key
fi
chmod 600 /data/ssh/ssh_host_*_key

/usr/sbin/sshd -t
/usr/sbin/sshd -D -e &

cd "$HOME"
exec ttyd -p 7681 -W -c "admin:${ACCESS_PASSWORD:?ACCESS_PASSWORD is required}" su - ubuntu
