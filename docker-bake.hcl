variable "VERSION" {
  default = "dev"
}

variable "VEGITO_DOCKER_PUBLIC_REPOSITORY" {
  default = "registry-public.vegito.app/vegito-app"
}

variable "VEGITO_DOCKER_CACHE_REPOSITORY" {
  default = "registry-cache.vegito.app/vegito-app"
}

variable "VEGITO_DOCKER_PUBLIC_IMAGES_VERSION" {
  default = "v0.0.62"
}

variable "VEGITO_SSH_BRIDGE_IMAGES_BASE_NAME" {
  default = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker-over-ssh-bridge"
}

variable "VEGITO_SSH_BRIDGE_CACHE_IMAGE" {
  default = "${VEGITO_DOCKER_CACHE_REPOSITORY}/vegito-docker-over-ssh-bridge/server"
}

variable "VEGITO_SSH_BRIDGE_IMAGE_VERSION" {
  default = "${VEGITO_SSH_BRIDGE_IMAGES_BASE_NAME}:server-${VERSION}"
}

variable "VEGITO_SSH_BRIDGE_IMAGE_LATEST" {
  default = "${VEGITO_SSH_BRIDGE_IMAGES_BASE_NAME}:server-latest"
}

variable "VEGITO_SSH_BRIDGE_DIR" {
  default = "."
}

variable "VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR" {
  default = "${VEGITO_SSH_BRIDGE_DIR}/.containers/buildx-cache"
}

variable "USE_REGISTRY_CACHE" {
  default = false
  type    = bool
}

variable "ENABLE_LOCAL_CACHE" {
  default = false
  type    = bool
}

variable "platforms" {
  default = ["linux/amd64", "linux/arm64"]
}

group "vegito-release" {
  targets = [
    "vegito-docker-ssh-bridge-server",
    "vegito-docker-ssh-bridge-server-nodejs",
  ]
}

group "vegito-release-ci" {
  targets = [
    "vegito-docker-ssh-bridge-server-ci",
    "vegito-docker-ssh-bridge-server-nodejs-ci",
  ]
}

group "vegito-docker-ssh-bridge-server-ci" {
  targets = [
    "vegito-docker-ssh-bridge-server-version-ci",
    "vegito-docker-ssh-bridge-server-latest-ci",
  ]
}

target "vegito-docker-ssh-bridge-server-base" {
  context    = "${VEGITO_SSH_BRIDGE_DIR}/server"
  dockerfile = "Dockerfile"
  # Both Dockerfile FROM arguments resolve to named Bake contexts.
  args = {
    go     = "go"
    debian = "debian"
  }
  contexts = {
    go     = "docker-image://${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker:trixie-debian-golang-v0.0.60"
    debian = "docker-image://${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker:trixie-debian-project-golang-docker-v0.0.60"
  }
}

target "vegito-docker-ssh-bridge-server-version-ci" {
  inherits = ["vegito-docker-ssh-bridge-server-base"]
  tags     = [VEGITO_SSH_BRIDGE_IMAGE_VERSION]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-version"] : [],
    [VEGITO_SSH_BRIDGE_IMAGE_LATEST]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? ["type=local,mode=max,dest=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-version"] : []
  )
  platforms = platforms
}

target "vegito-docker-ssh-bridge-server-latest-ci" {
  inherits = ["vegito-docker-ssh-bridge-server-base"]
  tags     = [VEGITO_SSH_BRIDGE_IMAGE_LATEST]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-latest"] : [],
    [VEGITO_SSH_BRIDGE_IMAGE_LATEST]
  )
  cache-to = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_CACHE_IMAGE},mode=max"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,mode=max,dest=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-latest"] : [],
    ["type=inline"]
  )
  platforms = platforms
}

target "vegito-docker-ssh-bridge-server" {
  inherits = ["vegito-docker-ssh-bridge-server-base"]
  tags = [
    VEGITO_SSH_BRIDGE_IMAGE_VERSION,
    VEGITO_SSH_BRIDGE_IMAGE_LATEST,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-latest"] : [],
    [VEGITO_SSH_BRIDGE_IMAGE_LATEST]
  )
}

# Optional Node.js-enabled SSH bridge variant.
# Common variables and cache toggles are declared above.

variable "VEGITO_SSH_BRIDGE_NODEJS_IMAGE_VERSION" {
  default = "${VEGITO_SSH_BRIDGE_IMAGES_BASE_NAME}:server-nodejs-${VERSION}"
}

variable "VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST" {
  default = "${VEGITO_SSH_BRIDGE_IMAGES_BASE_NAME}:server-nodejs-latest"
}

variable "VEGITO_SSH_BRIDGE_NODEJS_CACHE_IMAGE" {
  default = "${VEGITO_DOCKER_CACHE_REPOSITORY}/vegito-docker-over-ssh-bridge/server-nodejs"
}

group "vegito-docker-ssh-bridge-server-nodejs-ci" {
  targets = [
    "vegito-docker-ssh-bridge-server-nodejs-version-ci",
    "vegito-docker-ssh-bridge-server-nodejs-latest-ci",
  ]
}

target "vegito-docker-ssh-bridge-server-nodejs-base" {
  # Same Dockerfile and Go builder as the historical variant.
  inherits = ["vegito-docker-ssh-bridge-server-base"]
  args = {
    expose_node_bin = "true"
  }
  contexts = {
    debian = "docker-image://${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker:trixie-debian-project-nodejs-docker-${VEGITO_DOCKER_PUBLIC_IMAGES_VERSION}"
  }
}

target "vegito-docker-ssh-bridge-server-nodejs-version-ci" {
  inherits = ["vegito-docker-ssh-bridge-server-nodejs-base"]
  tags     = [VEGITO_SSH_BRIDGE_NODEJS_IMAGE_VERSION]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_NODEJS_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-nodejs-version"] : [],
    [VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST]
  )
  cache-to = concat(
    ENABLE_LOCAL_CACHE ? ["type=local,mode=max,dest=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-nodejs-version"] : []
  )
  platforms = platforms
}

target "vegito-docker-ssh-bridge-server-nodejs-latest-ci" {
  inherits = ["vegito-docker-ssh-bridge-server-nodejs-base"]
  tags     = [VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_NODEJS_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-nodejs-latest"] : [],
    [VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST]
  )
  cache-to = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_NODEJS_CACHE_IMAGE},mode=max"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,mode=max,dest=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-nodejs-latest"] : [],
    ["type=inline"]
  )
  platforms = platforms
}

target "vegito-docker-ssh-bridge-server-nodejs" {
  inherits = ["vegito-docker-ssh-bridge-server-nodejs-base"]
  tags = [
    VEGITO_SSH_BRIDGE_NODEJS_IMAGE_VERSION,
    VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST,
  ]
  cache-from = concat(
    USE_REGISTRY_CACHE ? ["type=registry,ref=${VEGITO_SSH_BRIDGE_NODEJS_CACHE_IMAGE}"] : [],
    ENABLE_LOCAL_CACHE ? ["type=local,src=${VEGITO_SSH_BRIDGE_LOCAL_CACHE_DIR}/server-nodejs-latest"] : [],
    [VEGITO_SSH_BRIDGE_NODEJS_IMAGE_LATEST]
  )
}
