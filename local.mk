LOCAL_DIR ?= $(CURDIR)

LOCAL_DOTENV_FILE ?= $(LOCAL_DIR)/.env
	
local-dotenv: $(LOCAL_DOTENV_FILE)
.PHONY: local-dotenv

$(LOCAL_DOTENV_FILE):
	@echo "📝 Generating .env file for local development..."
	@$(LOCAL_DIR)/dotenv.sh