# Optional Node.js-enabled SSH bridge variant.
# Loaded after docker-bake.hcl; common variables and cache toggles are defined there.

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
  context    = "${VEGITO_SSH_BRIDGE_DIR}/server"
  dockerfile = "Dockerfile.nodejs"
  args = {
    go     = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker:trixie-debian-golang-${VEGITO_DOCKER_PUBLIC_IMAGES_VERSION}"
    debian = "${VEGITO_DOCKER_PUBLIC_REPOSITORY}/vegito-docker:trixie-debian-project-nodejs-docker-${VEGITO_DOCKER_PUBLIC_IMAGES_VERSION}"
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
