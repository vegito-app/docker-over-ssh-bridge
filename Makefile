export 

REPOSITORY ?= dbndev
IMAGE := $(REPOSITORY)/ssh-bridge

PWD = $(CURDIR)

server-upgrade: build server-down server-up
.PHONY: server-upgrade

server-up: $(SSH_PUBLIC_KEY)
	@echo Launching ssh server
	@-docker compose rm -f -s server
	@docker compose up -d server
	@until nc -z localhost 22022 ; do echo waiting server ; sleep 1 ; done
	@echo server is running.
	@echo use "make server-logs" or "make server-logs-follow" to view server logs
.PHONY: server-up

server-logs:
	@docker compose logs server
.PHONY: server-logs

server-logs-follow:
	@docker compose logs --follow server
.PHONY: server-logs-follow

server-sh:
	@echo Launching ssh server shell
	@docker compose exec -it server bash
.PHONY: server-sh

server-down:
	@echo Removing ssh server container
	@docker compose down server
.PHONY: server-down

SSH_PRIVATE_KEY ?= $(CURDIR)/id_rsa
SSH_PUBLIC_KEY ?= $(CURDIR)/id_rsa.pub

SSH_KEYS = $(SSH_PRIVATE_KEY) $(SSH_PUBLIC_KEY)

$(SSH_KEYS): generate-ssh-keys

generate-ssh-keys: ssh-keys-rm 
	@echo Generating ssh keys
	@ssh-keygen -t rsa -b 4096 -f $(SSH_PRIVATE_KEY) -q -N ""
.PHONY: generate-ssh-keys

build:
	@echo Building image:
	@docker build \
	-f server/Dockerfile \
	-t $(IMAGE) server
.PHONY: build

push:
	@echo pushing image:
	@docker push $(IMAGE)
.PHONY: push

pull:
	@echo pulling image:
	@docker pull $(IMAGE)
.PHONY: pull

ssh-keys-rm:
	@rm -rf $(SSH_KEYS)
.PHONY: ssh-keys-rm

ensure-vscode-server-commit:
	@echo "Ensuring VSCode servers are installed"
	@docker exec \
	  -e VSCODE_SERVER_COMMIT \
	  -e VSCODE_SERVER_ARCH \
	  ssh-server \
	  docker-ssh-bridge-ensure-vscode-servers.sh
.PHONY: ensure-vscode-server-commit

ensure-vscode-store-volume:
	@docker volume inspect vscode-store > /dev/null 2>&1 || docker volume create vscode-store
	@echo "✅ Ensured VSCode store volume exists."
.PHONY: ensure-vscode-store-volume

# Versioned OCI image builds used by vegito-app/local reusable workflows.
GIT_HEAD_VERSION ?= $(shell git describe --tags --abbrev=7 --match "v*" 2>/dev/null)
VERSION ?= $(if $(GIT_HEAD_VERSION),$(GIT_HEAD_VERSION),latest)
export VERSION

VEGITO_DOCKER_BUILDX_BAKE ?= docker buildx bake --progress=plain -f docker-bake.hcl
export VEGITO_DOCKER_BUILDX_BAKE

include docker.mk

.PHONY: images-ci
images-ci: vegito-docker-images-ci

.PHONY: images
images: vegito-docker-images

.PHONY: docker-login
docker-login: vegito-docker-login

.PHONY: docker-buildx-setup
docker-buildx-setup: vegito-docker-buildx-setup

.PHONY: docker-tags-md-ci
docker-tags-md-ci: vegito-docker-buildx-tags-list-ci-md

# Temporary compatibility adapter for local@v1.45.0 Trivy workflow.
# Can be removed once the Make-independent reusable scan is released.
TRIVY_IMAGE ?= docker.io/aquasec/trivy:0.77.0
LOCAL_TRIVY_IMAGE_SCAN_INPUT ?=
LOCAL_TRIVY_IMAGE_SCAN_INPUT_SEVERITY ?= CRITICAL,HIGH
LOCAL_TRIVY_IMAGE_SCAN_INPUT_EXIT_CODE ?= 1
LOCAL_TRIVY_IMAGE_SCAN_OUTPUT_REPORT_HTML ?= trivy-report.html
TRIVY_CACHE_DIR ?= $(CURDIR)/.containers/trivy-cache

.PHONY: dotenv
dotenv:
	@echo "ℹ️ SSH Bridge uses runner environment variables; no .env generation required"

.PHONY: local-trivy-image-scan
local-trivy-image-scan:
	@test -n "$(LOCAL_TRIVY_IMAGE_SCAN_INPUT)" || { echo "Missing LOCAL_TRIVY_IMAGE_SCAN_INPUT" >&2; exit 2; }
	@mkdir -p "$(TRIVY_CACHE_DIR)"
	@docker run --rm \
	  --mount type=bind,src="$(CURDIR)",dst=/work \
	  --mount type=bind,src="$(TRIVY_CACHE_DIR)",dst=/root/.cache/trivy \
	  --mount type=bind,src="$(HOME)/.docker",dst=/root/.docker,readonly \
	  -w /work \
	  "$(TRIVY_IMAGE)" image \
	    --image-src remote \
	    --format template \
	    --template "@/work/.github/templates/trivy-html.tpl" \
	    --output "/work/$(LOCAL_TRIVY_IMAGE_SCAN_OUTPUT_REPORT_HTML)" \
	    --exit-code "$(LOCAL_TRIVY_IMAGE_SCAN_INPUT_EXIT_CODE)" \
	    --ignore-unfixed \
	    --scanners vuln \
	    --severity "$(LOCAL_TRIVY_IMAGE_SCAN_INPUT_SEVERITY)" \
	    "$(LOCAL_TRIVY_IMAGE_SCAN_INPUT)"
