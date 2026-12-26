# SSH Bridge

SSH Bridge project provides a bridge over SSH using Docker containers. It includes two components: the SSH client and the SSH server.

![IMG_1506](https://github.com/user-attachments/assets/955cdc8e-9631-46a0-b26b-2dacf269337d)

## Prerequisites

- Docker
- Docker Compose
- Make Utility

## Usage

We use `make` commands for various operations in this project. Below is a brief description of each command.

1. **Building the Docker image:**

```bash
make build
```
This command is used to build the Docker image.

2. **Pushing the Docker image:**

```bash
make push
```
This command pushes the built Docker image to the specified repository.

3. **Pulling the Docker image:**

```bash
make pull
```
This command pulls the image from the specified repository.

4. **Generating SSH Keys:**

```bash
make generate-ssh-keys
```
This command generates new SSH keys.

5. **Launching the SSH Server:**

```bash
make server-up
```
This command starts the SSH server.

6. **Launching the SSH Client with a local docker container:**

```bash
make proxy
```
This command starts the SSH tunnel from a local docker container.
It can be used if SSH is not installed locally.

7. **Launching the SSH Client from your machine directly**

Add this to your *.bashrc*. You have to adjust some values like `workspace/docker-ssh-bridge/id_rsa` to where you did clone the current project

```bash
# Distant docker socket over ssh
export SSH_DOCKER_SERVER_HOST=bbrodriguez.example.org
export SSH_DOCKER_SERVER_PORT=21312
export SSH_DOCKER_SERVER_USER=devuser

# Expose distand dockerd socket locally with DOCKER_HOST
client_ssh_docker_tunnel_host=localhost
client_ssh_docker_tunnel_port=23750
# ssh docker tunnel creation if not exist
nc -z ${client_ssh_docker_tunnel_host} ${client_ssh_docker_tunnel_port}
if [ $? -ne 0 ] ; then
    # if private key exists use it directly
    if [ -f workspace/docker-ssh-bridge/id_rsa ] ; then
        ssh -i workspace/docker-ssh-bridge/id_rsa -NL ${client_ssh_docker_tunnel_host}:${client_ssh_docker_tunnel_port}:/var/run/docker.sock ${SSH_DOCKER_SERVER_USER}@${SSH_DOCKER_SERVER_HOST} -p ${SSH_DOCKER_SERVER_PORT} &
    fi
fi

export DOCKER_HOST=tcp://${client_ssh_docker_tunnel_host}:${client_ssh_docker_tunnel_port}
```

8. **Cleaning up:**

```bash
make clean
```
This command deletes the generated SSH keys.


Use these commands as per your requirements.

## VS Code Remote Server Behavior

This project is commonly used together with **VS Code Remote‑SSH** and **Dev Containers**.  
By default, VS Code uploads its server components from the client machine when a remote
connection is established. This can consume a significant amount of bandwidth (for example
when working over a mobile or slow connection).

**Note about VS Code settings**

VS Code provides a setting that can partially control this behavior:

```
"remote.SSH.localServerDownload": "off"
```

This instructs VS Code to download the server directly from the remote host instead of
uploading it from the client. However, this setting only applies to **Remote‑SSH**.

When using **Dev Containers** (which internally uses the `remote‑containers` extension),
this option is ignored and VS Code may still attempt to upload server components.

The approach used in this project avoids relying on client‑side VS Code configuration.
By installing the server inside the container beforehand, both **Remote‑SSH** and
**Dev Containers** connections work consistently without requiring any special settings
on the developer machine.

This design intentionally avoids relying on client‑side VS Code settings.  
If the VS Code behavior becomes consistent in the future (for example if the
`remote.SSH.localServerDownload` setting is honored by **Dev Containers** as well),
this additional pre‑installation layer may become unnecessary and could be removed.

A tracking issue was opened upstream to document this limitation:
https://github.com/microsoft/vscode-remote-release/issues/11460

To avoid this behavior, the container can **pre‑install the VS Code server** before the first
connection.

### Default VS Code behavior vs this project

Normally, when VS Code connects through **Remote‑SSH**, it performs the following steps:

```mermaid
flowchart LR
    VSCode[VS Code Client]
    Upload[Upload VS Code Server]
    RemoteHost[Remote Host]

    VSCode --> Upload --> RemoteHost
```

This means the VS Code client uploads ~100–200 MB of server binaries and extensions over SSH.
On slow networks (for example mobile connections), this can noticeably delay the first connection.

With **SSH Bridge**, the server components are installed **before the connection happens**:

```mermaid
flowchart LR
    Start[Container Start]
    Install[ensure-vscode-servers.sh]
    Cache[/vscode volume cache/]
    VSCode[VS Code Client]
    Ready[Remote environment ready]

    Start --> Install --> Cache
    VSCode --> Ready
```

As a result, when VS Code connects it finds the server already installed and **skips the upload step**.

The container entrypoint automatically runs:

```
ensure-vscode-servers.sh
```

This script ensures that both components are installed if missing:

- the **Remote‑SSH server**
- the **Dev Containers server**


The installation is **idempotent**, meaning it runs safely on every container start and
installs components only when necessary.

### Connection flow overview

The following diagram summarizes how VS Code connects when using **Remote‑SSH** and **Dev Containers** with this bridge:

```mermaid
flowchart LR
    VSCode[VS Code Client]
    SSH[Remote‑SSH Server<br/>~/.vscode-server]
    DevContainers[Dev Containers Server<br/>/vscode/vscode-server]
    Container[Dev Container]
    Volume[/vscode volume<br/>persistent cache/]

    VSCode --> SSH
    SSH --> DevContainers
    DevContainers --> Container
    DevContainers --> Volume
```

In this setup:

- The **Remote‑SSH server** runs on the host and handles the initial connection.
- The **Dev Containers server** runs inside the container environment.
- The `/vscode` volume stores the server binaries and extension cache so that
  VS Code does not need to upload them from the client on each connection.

### Selecting the VS Code server commit

The commit used to install the server can be controlled via environment variables:

```
VSCODE_SERVER_COMMIT
VSCODE_SERVER_ARCH
```

They are defined in `docker-compose.yml` with sensible defaults:

```
VSCODE_SERVER_COMMIT=${VSCODE_SERVER_COMMIT:-0870c2a0c7c0564e7631bfed2675573a94ba4455}
VSCODE_SERVER_ARCH=${VSCODE_SERVER_ARCH:-linux-x64}
```

You can override them when starting the server:

```
VSCODE_SERVER_COMMIT=<commit> make server
```

### Updating the server without rebuilding the image

The project also provides a helper target:

```
make ensure-vscode-server-commit
```

This command installs the corresponding server in the running container.

This allows updating the VS Code server **without rebuilding the Docker image or
recreating the container**.

This design keeps the image simple while avoiding unnecessary uploads from the VS Code
client.

**Note:**
The `REPOSITORY` variable can be set to your Docker Hub username or any other registry where you wish to push your images. If not specified, it defaults to `dbndev`.

```bash
make push REPOSITORY=your_dockerhub_username
```

Please ensure that you have proper permissions set for your SSH files/directory.

Enjoy using SSH Bridge!

## AI Nestor — rootless Docker

Run this variant **inside AI Nestor as nestor**. It uses the existing bridge
image with a dedicated startup script. The standalone Compose file deliberately
does not inherit the host bridge's KVM device, TCP Docker proxy, credentials,
external VS Code volume or SSH directory. Use this checkout at
`/workspaces/docker-ssh-bridge` and keep it available while the service runs.
Set `NESTOR_BRIDGE_IMAGE` to an image available to the inner daemon if needed.

Give access only to a trusted agent. Container root maps to the unprivileged
Nestor user on rootless Docker. Socket access grants control of the entire
inner daemon, including the ability to bind other paths accessible to Nestor.
A shared /workspaces exposes the underlying lab files and any writable
container state there. For isolation, give Nestor a separate workspace and
keep the daemon data directory outside that workspace.

1. Provision the agent's **public** key file in Nestor, outside the shared
   workspace. Keep the private key on the client.
2. Run the preflight and deploy from the checked-out branch:

```sh
cd /workspaces/docker-ssh-bridge
export NESTOR_AUTHORIZED_KEYS="$HOME/.ssh/nestor-bridge.pub"
sh nestor.sh check
sh nestor.sh up
sh nestor.sh verify
```

The check runs a disposable container with the same image and no bridge
mounts. If runc reports a denied proc mount here, inspect the **outer**
Nestor container and kernel logs on pc-vanves before retrying:

```sh
docker inspect ai-nestor-nestor-1 --format 'privileged={{.HostConfig.Privileged}} security={{json .HostConfig.SecurityOpt}}'
docker exec ai-nestor-nestor-1 findmnt -R /proc
docker logs --tail 100 ai-nestor-nestor-1
```

This failure precedes the inner entrypoint. Changing sshd or running sleep
cannot fix it. Check for masked paths, nested mounts under /proc and kernel
denials. Compare the running outer container to its declared configuration.
No hardware device is required by default. Review device additions in
`docker-compose.nestor.yml` and ensure Nestor itself has access first.

SSH listens on Nestor loopback only (default 22022, override with
`NESTOR_SSH_PORT`). No port on pc-vanves needs to be published.
For a client with existing SSH access to lab and permission to run Docker
there, use the following SSH config. Adjust the outer container name and
identity file. The proxy needs nc inside Nestor.

```sshconfig
Host nestor-bridge
    HostName 127.0.0.1
    HostKeyAlias nestor-bridge
    Port 22022
    User root
    IdentityFile ~/.ssh/nestor-bridge
    IdentitiesOnly yes
    ProxyCommand ssh -T lab docker exec -i ai-nestor-nestor-1 nc 127.0.0.1 %p
```

Compare the fingerprint with the one printed by verify before accepting.
The agent does not need lab credentials if the operator provides a separate
restricted forwarding path. Do not give the agent access to the outer daemon.

```sh
ssh nestor-bridge 'cd /workspaces/docker-ssh-bridge && git status -sb && docker info --format "{{.ID}}"'
```

Compare the ID with `docker info --format '{{.ID}}'` in Nestor.
Use `sh nestor.sh logs` for diagnostics and `sh nestor.sh down` to remove
the bridge. The named host-key volume survives recreation. Recreate the
service after rotating the authorized key or restarting the rootless daemon
if its socket inode has changed.


## CI releases (DockerSphere / Buildx Bake)

The `main` branch reuses `vegito-app/local` release workflows at `v1.45.0`
to generate a version, build/push the multi-platform server image, publish
release metadata, and finalize the GitHub release. The self-hosted runner needs
the same Docker helpers and registry credentials as the Android and AI Nestor
projects.

The Bake release group is `vegito-release-ci` and produces two variants from
the **same** `server/Dockerfile`. Bake selects the parent images using named
contexts `go` and `debian`, with `ARG go=go` and `ARG debian=debian`
resolved by the shared target. Direct standalone `docker build` still uses
the historical default image arguments.

| Variant | Debian parent image | Published tags |
|---|---|---|
| Golang | `trixie-debian-project-golang-docker-v0.0.60` | `server-<VERSION>`, `server-latest` |
| Node.js | `trixie-debian-project-nodejs-docker-v0.0.62` | `server-nodejs-<VERSION>`, `server-nodejs-latest` |

Both variants keep the historical Go builder context
`trixie-debian-golang-v0.0.60`. They use independent cache references.
The Node.js variant additionally sets `expose_node_bin=true`, which exposes
`node`, `npm`, and `npx` through `/usr/local/bin` to non-interactive SSH
sessions (needed by T3 Code device hosts). The Golang variant retains the
same dependencies without that extra setup.

Inspect the release graph without building or pushing:

```sh
VERSION=v0.1.0 docker buildx bake -f docker-bake.hcl --print vegito-release-ci
make -n images-ci
```

Build and push using the reusable workflow's Make interface:

```sh
make docker-login
make docker-buildx-setup
VERSION=v0.1.0 make images-ci
VERSION=v0.1.0 make docker-tags-md-ci
```

`USE_REGISTRY_CACHE=true` enables registry cache import and export.
`ENABLE_LOCAL_CACHE=true` enables optional local Buildx cache for an
existing cache directory; registry cache and image tags are independent.

The historical `make build` still builds the standalone `dbndev/ssh-bridge`
image locally. This CI does not automatically replace containers already using
that legacy tag. For a deployed Compose service, explicitly set `IMAGE` to
the new `:server-<VERSION>` (or `:server-latest`) tag and recreate it after
validating its SSH and Node.js functionality.
