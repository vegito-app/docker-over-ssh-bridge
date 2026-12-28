LOCAL_DIR ?= $(CURDIR)

local-dotenv: 
	@echo "📝 Generating .env file for local development..."
	@$(LOCAL_DIR)/dotenv.sh
.PHONY: local-dotenv