# Codex Ubuntu

Codex in an Ubuntu 24.04 browser workspace with extra compute and storage.

## Overview

This template runs [Codex](https://github.com/openai/codex), OpenAI's terminal coding agent,
inside an Ubuntu 24.04 LTS container that exposes a browser terminal and a real OpenSSH server.
You can open the HTTPS URL or connect as `ubuntu` with your SSH key and get a `bash` shell with the
`codex` CLI already installed. The larger compute size and persistent disk provide more room for
builds and repositories than the standard Codex template.

The image is built from the Dockerfile in this directory: Ubuntu 24.04 LTS (pinned by digest),
Ubuntu's Node.js and npm packages, [ttyd](https://github.com/tsl0922/ttyd) 1.7.7 (verified against
a pinned SHA-256), and `@openai/codex` pinned to an exact version. Nothing floats on `latest`, so
a restart gives you the same environment.

## What you get by hosting it

- An HTTPS URL for the terminal, with no port forwarding or tunnel to manage.
- An OpenSSH server on container port 22 with key-only authentication. The deployment provider
  must publish that port through a raw TCP endpoint before it is reachable from the internet.
- 2 vCPUs and 2 GiB of memory for builds and agent tasks.
- A 5 GiB volume mounted at `/data`. `HOME` is set to `/data/home`, so your CLI login, shell
  history, and any repositories you clone survive restarts, redeploys, and version upgrades.
- The terminal password stored as a managed secret rather than baked into the image.
- Deploys are health-gated: a container that does not answer is rolled back to the last healthy
  image instead of leaving you with a dead URL.

## What you need before deploying

- An SSH public key, such as the contents of `~/.ssh/id_ed25519.pub`.
- The browser-terminal access password is generated for you if you leave it blank.
- Optionally, an [OpenAI API key](https://platform.openai.com/api-keys): otherwise you sign in
  from inside the terminal with `codex login`.

## Configuration

| Variable | Required | What it does |
|---|---|---|
| `SSH_PUBLIC_KEY` | yes | Authorizes SSH access for the `ubuntu` user. Paste one public key, such as the contents of `~/.ssh/id_ed25519.pub`; never provide the private key. |
| `ACCESS_PASSWORD` | yes | HTTP basic-auth password for the terminal, username `admin`. Generated (16 chars) when left blank; editable afterwards. |
| `OPENAI_API_KEY` | no | Authenticates the CLI without an interactive login. Leave blank to run `codex login` in the terminal instead. |

Set by the template, not by you: `HOME=/data/home` (puts your home directory on the volume).

## After deploy

### Browser terminal

1. Open the service URL. The browser asks for HTTP basic auth: username `admin`, password
   `ACCESS_PASSWORD`. If it was generated, read it from the service's variables.
2. You land in a `bash` shell in `/data/home`.
3. Run `codex`. If you did not set `OPENAI_API_KEY`, run `codex login` first and follow the
   prompts.
4. That login persists. Because `HOME` is on the volume, the CLI's config survives restarts: you
   do not re-authenticate after every deploy.
5. Clone your repository into `/data/home` (or anywhere under `/data`) so your work persists too.
   Files written outside `/data` are lost when the container is replaced.

### SSH

The template's HTTPS service URL exposes only the browser terminal. In your deployment provider,
publish container port 22 as a raw TCP endpoint, then connect using the hostname and port it gives
you:

```bash
ssh -p <public-port> ubuntu@<public-host>
```

SSH password and root login are disabled. The server accepts only `SSH_PUBLIC_KEY`. SSH host keys
are stored in `/data/ssh`, so the server fingerprint survives restarts and redeploys. If you run
the image yourself with Docker, publish both ports:

```bash
docker run -p 7681:7681 -p 2222:22 \
  -e ACCESS_PASSWORD='<browser-password>' \
  -e SSH_PUBLIC_KEY="$(cat ~/.ssh/id_ed25519.pub)" \
  -v codex-ubuntu-data:/data \
  ghcr.io/insforge/insta-oss/templates/codex-ubuntu:0.2.0

ssh -p 2222 ubuntu@localhost
```

## Links

- Upstream: <https://github.com/openai/codex>
- Package: [`@openai/codex`](https://www.npmjs.com/package/@openai/codex)
- ttyd: <https://github.com/tsl0922/ttyd>
- License: Apache-2.0 (upstream `openai/codex`).
