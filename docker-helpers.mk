# Docker helper discovery
#
# Empty directory: resolve helpers using PATH.
# Explicit directory: prioritize helpers from that directory.

VEGITO_DOCKER_HELPER_INSTALL_DIR ?=

ifneq ($(strip $(VEGITO_DOCKER_HELPER_INSTALL_DIR)),)
export PATH := $(abspath $(VEGITO_DOCKER_HELPER_INSTALL_DIR)):$(PATH)
endif

# Buildx lifecycle

vegito-docker-buildx-setup:
	@docker-buildx-setup
.PHONY: vegito-docker-buildx-setup

vegito-docker-buildx-status:
	@docker-buildx-status
.PHONY: vegito-docker-buildx-status

vegito-docker-buildx-rm:
	@docker-buildx-rm
.PHONY: vegito-docker-buildx-rm

vegito-docker-buildx-restart:
	@docker-buildx-restart
.PHONY: vegito-docker-buildx-restart

vegito-docker-buildx-clean:
	@docker-buildx-clean --all --force
.PHONY: vegito-docker-buildx-clean

vegito-docker-buildx-configure-dns:
	@docker-buildx-configure-dns
.PHONY: vegito-docker-buildx-configure-dns

# Docker contexts

vegito-docker-buildx-context-arm:
	@docker-context-arm
.PHONY: vegito-docker-buildx-context-arm

vegito-docker-buildx-context-arm-rm:
	@docker-context-arm-rm
.PHONY: vegito-docker-buildx-context-arm-rm

# Binfmt

vegito-docker-binfmt-setup:
	@docker-binfmt-setup
.PHONY: vegito-docker-binfmt-setup

# Buildx cache management

vegito-docker-buildx-cache-status:
	@docker-buildx-cache-status
.PHONY: vegito-docker-buildx-cache-status

vegito-docker-buildx-cache-clean:
	@docker-buildx-cache-clean --force
.PHONY: vegito-docker-buildx-cache-clean

# Docker diagnostics

vegito-docker-containers-inspect:
	@docker-containers-inspect
.PHONY: vegito-docker-containers-inspect

vegito-docker-containers-security:
	@docker-containers-security
.PHONY: vegito-docker-containers-security

vegito-docker-containers-resources:
	@docker-containers-resources
.PHONY: vegito-docker-containers-resources

vegito-docker-daemon-status:
	@docker-daemon-status
.PHONY: vegito-docker-daemon-status

vegito-docker-self-status:
	@docker-self-status
.PHONY: vegito-docker-self-status

BUILDX_BAKE_DAG_ITEMS ?= target group variable

vegito-docker-check-buildx-bake-duplicates: $(BUILDX_BAKE_DAG_ITEMS:%=check-buildx-bake-duplicates-%)
.PHONY: vegito-docker-check-buildx-bake-duplicates

$(BUILDX_BAKE_DAG_ITEMS:%=check-buildx-bake-duplicates-%):
	@kind="$(@:check-buildx-bake-duplicates-%=%)"; \
	echo "=== Duplicate $$kind declarations ==="; \
	git grep -h "^$$kind \"" -- '*docker-bake.hcl' \
	| sed "s/^$$kind \"//" \
	| sed 's/".*//' \
	| sort \
	| uniq -d \
	| while IFS= read -r name; do \
		printf '\n%s\n' "$$name"; \
		git grep -nF "$$kind \"$$name\"" -- '*docker-bake.hcl'; \
	done
.PHONY: $(BUILDX_BAKE_DAG_ITEMS:%=check-buildx-bake-duplicates-%)

VEGITO_DOCKER_HELPERS_REQUIRED ?= \
	docker-buildx-setup \
	docker-buildx-status \
	docker-buildx-rm \
	docker-buildx-restart \
	docker-buildx-clean \
	docker-buildx-cache-status \
	docker-buildx-cache-clean \
	docker-buildx-configure-dns \
	docker-context-arm \
	docker-context-arm-rm \
	docker-binfmt-setup \
	docker-registry-login

vegito-docker-helper-check:
	@echo "Helper directory: $(VEGITO_DOCKER_HELPER_INSTALL_DIR)"
	@echo "Checking Docker helpers..."
	@set -e; \
	for helper in $(VEGITO_DOCKER_HELPERS_REQUIRED); do \
		if path="$$(command -v "$$helper")"; then \
			printf '%-40s %s\n' "$$helper" "$$path"; \
		else \
			echo "Missing helper: $$helper" >&2; \
			exit 1; \
		fi; \
	done
.PHONY: vegito-docker-helper-check