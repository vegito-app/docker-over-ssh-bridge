ARG go=registry-public.vegito.app/vegito-app/vegito-docker:trixie-debian-golang-v0.0.60
ARG debian=registry-public.vegito.app/vegito-app/vegito-docker:trixie-debian-project-golang-docker-v0.0.60

FROM ${go} AS go-build
ARG debian_version=trixie
ARG TARGETPLATFORM

ARG uid=1000
ARG gid=1000
ARG go_pkg=/home/debian/go/pkg
ARG go_cache=/home/debian/.cache/go-build
ENV GOMODCACHE=${go_pkg}/mod
ENV GOCACHE=${go_cache}
ENV GOBIN=/home/debian/go/bin
ENV CGO_ENABLED=0
RUN --mount=type=cache,id=vegito-debian-${TARGETPLATFORM}-${debian_version}-root-go-pkg,target=${go_pkg},sharing=locked,uid=${uid},gid=${gid} \
    --mount=type=cache,id=vegito-debian-${TARGETPLATFORM}-${debian_version}-root-go-build,target=${go_cache},sharing=locked,uid=${uid},gid=${gid} \
    go install -v github.com/jesseduffield/lazydocker@v0.25.2

FROM ${debian}

ARG TARGETPLATFORM

USER root

# Only the Node.js Bake variant requests system-wide Node binaries.
# A non-interactive SSH session does not load the user's NVM shell setup.
ARG expose_node_bin=false
RUN set -eu; \
    if [ "${expose_node_bin}" = "true" ]; then \
      for bin in node npm npx; do \
        source_path="$(command -v "$bin")"; \
        test -n "$source_path" && test -x "$source_path"; \
        ln -sf "$source_path" "/usr/local/bin/$bin"; \
      done; \
      /usr/local/bin/node --version; \
    fi
ARG debian_version=trixie

RUN --mount=type=cache,id=vegito-debian-${debian_version}-${TARGETPLATFORM}-apt-cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=vegito-debian-${debian_version}-${TARGETPLATFORM}-apt-lib,target=/var/lib/apt,sharing=locked \
    apt-get update && apt-get install -y \
    bash-completion \
    curl \
    git \
    btop \
    htop \
    jq \
    make \
    net-tools \
    netcat-openbsd \
    openssh-client \
    openssh-server \
    procps \
    socat \
    sudo \
    tini \
    tmux \
    tree \
    unzip \
    vim \
    && rm -rf /var/lib/apt/lists/*

# Configuration du server SSH
RUN mkdir -p /var/run/sshd

USER root

ARG non_root_user=dockersshbridge
ARG uid=1000
ARG gid=1000

# 👤 Rename non root user
RUN usermod -l ${non_root_user} ${NON_ROOT_USER} \
    && groupmod -n ${non_root_user} ${NON_ROOT_USER} \
    && \
    echo "${non_root_user}:${non_root_user}" | chpasswd && \
    adduser ${non_root_user} sudo && \
    echo "${non_root_user} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${non_root_user} && \
    chmod 0440 /etc/sudoers.d/${non_root_user}

USER ${non_root_user}    

ENV NON_ROOT_USER=${non_root_user}

WORKDIR ${NON_ROOT_HOME}

ENV PATH=${PATH}:${NON_ROOT_HOME}/go/bin

# Configuration des permissions correctes pour le dossier .ssh
WORKDIR /workspaces 
RUN chmod 707 .


# Configuration des permissions correctes pour le dossier .ssh
RUN mkdir ${NON_ROOT_HOME}/.ssh && \
    chmod 700 ${NON_ROOT_HOME}/.ssh

COPY container/ensure-vscode-servers.sh /usr/local/bin/docker-ssh-bridge-ensure-vscode-servers.sh
COPY container/entrypoint.sh            /usr/local/bin/docker-ssh-bridge-entrypoint.sh
COPY container/install.sh               /usr/local/bin/docker-ssh-bridge-install.sh
COPY container/run.sh                   /usr/local/bin/docker-ssh-bridge-run.sh
COPY container/healthcheck.sh           /usr/local/bin/docker-ssh-bridge-healthcheck.sh

# called from entrypoint so the /vscode volume is mounted
COPY container/vscode-server-install.sh /usr/local/bin/docker-ssh-bridge-vscode-server-install.sh
# called from entrypoint so the /vscode volume is mounted
COPY container/vscode-remote-containers-server-install.sh   /usr/local/bin/docker-ssh-bridge-vscode-remote-containers-server-install.sh

ENTRYPOINT [ "tini", "--", "docker-ssh-bridge-entrypoint.sh" ]
CMD [ "docker-ssh-bridge-run.sh" ]
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 CMD [ "docker-ssh-bridge-healthcheck.sh" ]

COPY --from=go-build /home/debian/go/bin/lazydocker /usr/local/bin/lazydocker