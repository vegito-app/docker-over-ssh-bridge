#!/bin/bash

# This script is run on the host as devcontainer 'initializeCommand' 
# (cf. https://containers.dev/implementors/json_reference/#lifecycle-scripts)

set -euo pipefail

trap "echo Exited with code $?." EXIT

projectName=${VEGITO_PROJECT_NAME:-vegito-local}
projectUser=${VEGITO_PROJECT_USER:-local-developer-id}
localDockerComposeProjectName=${VEGITO_COMPOSE_PROJECT_NAME:-$projectName-$projectUser}

DEV_GOOGLE_CLOUD_PROJECT_ID=${DEV_GOOGLE_CLOUD_PROJECT_ID:-moov-dev-439608}

GOOGLE_CLOUD_PROJECT_ID=${GOOGLE_CLOUD_PROJECT_ID:-${DEV_GOOGLE_CLOUD_PROJECT_ID}}

currentWorkingDir=${WORKING_DIR:-${PWD}}
dockerSocket="${VEGITO_DOCKER_SOCKET:-/var/run/docker.sock}"

# Docker
if [ -z "${DOCKER_GID:-}" ] && [ -S "${dockerSocket}" ]; then
    DOCKER_GID="$(stat -c '%g' "${dockerSocket}")"
fi

# KVM
if [ -z "${KVM_GID:-}" ] && [ -c /dev/kvm ]; then
    KVM_GID="$(stat -c '%g' /dev/kvm)"
fi

# Render
if [ -z "${RENDER_GID:-}" ] && [ -c /dev/dri/renderD128 ]; then
    RENDER_GID="$(stat -c '%g' /dev/dri/renderD128)"
fi

# Video
if [ -z "${VIDEO_GID:-}" ] && [ -c /dev/dri/card0 ]; then
    VIDEO_GID="$(stat -c '%g' /dev/dri/card0)"
fi

DOCKER_GID="${DOCKER_GID:-}"
KVM_GID="${KVM_GID:-}"
RENDER_GID="${RENDER_GID:-}"
VIDEO_GID="${VIDEO_GID:-}"

# Ensure the current working directory exists.
# Create default .env file with minimum required values to start.
localDotenvFile=${currentWorkingDir}/.env
[ -f ${localDotenvFile} ] || cat <<EOF > ${localDotenvFile}
######################################################################## 
# After setting up values in this file, rebuild the local containers.  #
########################################################################
#  
# Please set the values in this section according to your personnal values.
#------------------------------------------------------- 
# 
# Trigger the local project display name in Docker Compose.
COMPOSE_PROJECT_NAME=${localDockerComposeProjectName}
# Make sure to set the correct values for using your personnal credentials IAM permissions. 
VEGITO_PROJECT_USER=${VEGITO_PROJECT_USER:-${USER:-vegito-developer-id}}
# 
GOOGLE_CLOUD_PROJECT_ID=${DEV_GOOGLE_CLOUD_PROJECT_ID}
#------------------------------------------------------- 
# The following resources are used for the local development environment:
# LOCAL_DOCKER_PUBLIC_IMAGES_BASE_NAME=${LOCAL_DOCKER_PUBLIC_IMAGES_BASE_NAME}
# 
LC_TIME=${LC_TIME:-}
TZ=${TZ:-UTC}
# 
DEV_GOOGLE_IDP_OAUTH_KEY_SECRET_ID=projects/${DEV_GOOGLE_CLOUD_PROJECT_ID}/secrets/google-idp-oauth-key/versions/latest
DEV_GOOGLE_IDP_OAUTH_CLIENT_ID_SECRET_ID=projects/${DEV_GOOGLE_CLOUD_PROJECT_ID}/secrets/google-idp-oauth-client-id/versions/latest
DEV_STRIPE_KEY_SECRET_SECRET_ID=projects/${DEV_GOOGLE_CLOUD_PROJECT_ID}/secrets/stripe-key/versions/latest
# 
VEGITO_DOCKER_SOCKET=${dockerSocket}
#
DOCKER_GID=${DOCKER_GID}
KVM_GID=${KVM_GID}
RENDER_GID=${RENDER_GID}
VIDEO_GID=${VIDEO_GID}
#
VEGITO_DOCKER_HARDWARE_PROFILE=${VEGITO_DOCKER_HARDWARE_PROFILE:-auto}
VEGITO_DOCKER_SOCKET_PROFILE=${VEGITO_DOCKER_SOCKET_PROFILE:-auto}
#
# VEGITO_DOCKER_DEBIAN_DESKTOP_X_DISPLAY_MODE=${VEGITO_DOCKER_DEBIAN_DESKTOP_X_DISPLAY_MODE:-auto}
#----------------------------------------------------------------|
#________________________________________________________________|
EOF
