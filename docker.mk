include docker-helpers.mk

export VEGITO_DOCKER_PUBLIC_IMAGES_VERSION ?= v0.0.62

# Google Cloud Registry (GCR) configuration
GOOGLE_CLOUD_DOCKER_REGISTRY ?= $(GOOGLE_CLOUD_REGION)-docker.pkg.dev
GOOGLE_CLOUD_PROJECT_DOCKER_REGISTRY ?= $(GOOGLE_CLOUD_DOCKER_REGISTRY)/$(GOOGLE_CLOUD_PROJECT_ID)

VEGITO_DOCKER_PUBLIC_REPOSITORY ?= docker.io/vegitoapp
VEGITO_DOCKER_CACHE_REPOSITORY  ?= registry-cache.vegito.app/vegito-app

DOCKER ?= docker

vegito-docker-gcr-login: gcloud-auth-docker
	@echo "Logging into $(GOOGLE_CLOUD_PROJECT_DOCKER_REGISTRY)"
	@$(DOCKER) login $(GOOGLE_CLOUD_PROJECT_DOCKER_REGISTRY)
.PHONY: vegito-docker-gcr-login

# include docker-io.mk

export VEGITO_DOCKER_REGISTRIES ?= lab

vegito-docker-images-multi-registry-release-ci: vegito-docker-buildx-images-release-ci
	@echo "✅ CI Built and pushed images to all registries successfully."
.PHONY: vegito-docker-images-multi-registry-release-ci

vegito-docker-images-multi-registry-release: vegito-docker-buildx-images-release
	@echo "✅ CI Built and load images to local docker context."
.PHONY: vegito-docker-images-multi-registry-release

vegito-docker-images-gcr-release-ci: vegito-docker-buildx-images-release-ci
.PHONY: vegito-docker-gcr-images-ci

vegito-docker-login:
	@docker-registry-login
.PHONY: vegito-docker-login

vegito-docker-gcr-images-release: vegito-docker-buildx-images-release
.PHONY: vegito-docker-gcr-images-release

# Allow a CI environment variable to override this value if a shorten build is more suitable.
VEGITO_DOCKER_IMAGES_CI_RELEASE_TARGETS ?= vegito-docker-images-multi-registry-release-ci

# Build all images (CI)
# In this variant, images are built and pushed to the remote registry.
vegito-docker-images-ci: $(VEGITO_DOCKER_IMAGES_CI_RELEASE_TARGETS)
.PHONY: vegito-docker-images-ci

vegito-docker-images: vegito-docker-images-multi-registry-release
.PHONY: vegito-docker-images

vegito-docker-clean: 
	@echo "🧹 Cleaning up Docker..."
	@$(DOCKER) system prune --all --force
.PHONY: vegito-docker-clean

vegito-docker-clean-all:
	@$(MAKE) -j \
	  vegito-docker-clean \
	  vegito-docker-buildx-clean \
	  vegito-docker-buildx-cache-clean
.PHONY: vegito-docker-clean-all


# This is used to build a specific group of Docker Bake targets.
# The value can be set to any of the groups named with '*-release' suffix, defined in the docker-bake.hcl file.
# For example, if you have a group called "vegito-app-release", you can set this variable to "vegito-app".
LOCAL_DOCKER_BUILDX_RELEASE_IMAGES_GROUPS ?= vegito-release

vegito-docker-buildx-groups-images-release: $(LOCAL_DOCKER_BUILDX_RELEASE_IMAGES_GROUPS:%=vegito-docker-buildx-%-images-release)
.PHONY: vegito-docker-buildx-groups-images-release

$(LOCAL_DOCKER_BUILDX_RELEASE_IMAGES_GROUPS:%=vegito-docker-buildx-%-images-release):
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:vegito-docker-buildx-%-images=%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --load $(@:vegito-docker-buildx-%-images=%)
.PHONY: $(LOCAL_DOCKER_BUILDX_RELEASE_IMAGES_GROUPS:%=vegito-docker-buildx-%-images-release)

vegito-docker-buildx-images-multi-registry-release-ci: $(VEGITO_DOCKER_REGISTRIES:%=vegito-docker-buildx-%-images-release-ci)
.PHONY: vegito-docker-buildx-images-multi-registry-release-ci

$(VEGITO_DOCKER_REGISTRIES:%=vegito-docker-buildx-%-images-release-ci):
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:vegito-docker-buildx-%-images-ci=%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --push $(@:vegito-docker-buildx-%-images-ci=%-ci)
.PHONY: $(VEGITO_DOCKER_REGISTRIES:%=vegito-docker-buildx-%-images-release-ci)

VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS ?= \
  vegito-release

vegito-docker-buildx-group-tags-list-ci: $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS:%=%-docker-buildx-group-tags-list-ci)
.PHONY: vegito-docker-buildx-group-tags-list-ci

$(VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS:%=%-docker-buildx-group-tags-list-ci):
	$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:%-docker-buildx-group-tags-list-ci=%-ci) | jq -r '.target | to_entries[] | .value.tags[]'
.PHONY: $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS:%=%-docker-buildx-group-tags-list-ci)

VEGITO_DOCKER_BAKE_RELEASE_MD ?= docker-bake-release-md
VEGITO_DOCKER_BAKE_GRAPHS_DIR ?= docker-graphs

vegito-docker-buildx-tags-list-ci-md:
	@echo "### 🐳 Docker Release Image Tags (excluding latest):"
	@echo ""
	@set -eu; \
	tmpdir=$$(mktemp -d); \
	trap 'rm -rf -- "$$tmpdir"' EXIT; \
	for group in $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS_BUILD_GROUPS); do \
		json="$$tmpdir/bake.json"; \
		$(VEGITO_DOCKER_BUILDX_BAKE) --print "$$group-ci" > "$$json"; \
		VERSION="$(VERSION)" \
			$(VEGITO_DOCKER_BAKE_RELEASE_MD) \
				"$$group" \
				"$$json" \
				"$(VEGITO_DOCKER_BAKE_GRAPHS_DIR)"; \
	done
.PHONY: vegito-docker-buildx-tags-list-ci-md

$(VEGITO_DOCKER_BUILDX_BAKE_TARGETS:%=vegito-docker-buildx-%-images-update-local):
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:vegito-docker-buildx-%-images-update-local=vegito-%)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --load $(@:vegito-docker-buildx-%-images-update-local=vegito-%)
.PHONY: $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS:%=vegito-docker-buildx-%-images-update-local)

$(VEGITO_DOCKER_BUILDX_BAKE_TARGETS:%=vegito-docker-buildx-%-images-update):
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(@:vegito-docker-buildx-%-images-update=vegito-%-ci)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --push $(@:vegito-docker-buildx-%-images-update=vegito-%-ci)
.PHONY: $(VEGITO_DOCKER_BUILDX_BAKE_TARGETS:%=vegito-docker-buildx-%-images-update)

VEGITO_DOCKER_IMAGES_RELEASE_TARGET ?= vegito-release

vegito-docker-buildx-images-release:
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(VEGITO_DOCKER_IMAGES_RELEASE_TARGET)
	@$(VEGITO_DOCKER_BUILDX_BAKE) --load $(VEGITO_DOCKER_IMAGES_RELEASE_TARGET)
.PHONY: vegito-docker-buildx-images-release

vegito-docker-buildx-images-release-ci:
	@$(VEGITO_DOCKER_BUILDX_BAKE) --print $(VEGITO_DOCKER_IMAGES_RELEASE_TARGET)-ci
	@$(VEGITO_DOCKER_BUILDX_BAKE) --push $(VEGITO_DOCKER_IMAGES_RELEASE_TARGET)-ci
.PHONY: vegito-docker-buildx-images-release-ci
