# =============================================================================
# MOXFIELD TERRAFORM - MAKEFILE
# =============================================================================

.PHONY: help init plan apply destroy clean test examples

.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[36m
GREEN := \033[32m
YELLOW := \033[33m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "${BLUE}Moxfield Terraform Module${NC}"
	@echo ""
	@echo "${GREEN}Available commands:${NC}"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  ${YELLOW}%-20s${NC} %s\n", $$1, $$2}'

init: ## Initialize Terraform
	@echo "${BLUE}Initializing Terraform...${NC}"
	terraform init

plan: init ## Show execution plan
	@echo "${BLUE}Planning...${NC}"
	terraform plan

apply: init ## Apply Terraform configuration
	@echo "${BLUE}Applying configuration...${NC}"
	terraform apply

apply-auto: init ## Apply Terraform with auto-approve
	@echo "${BLUE}Applying configuration (auto-approve)...${NC}"
	terraform apply -auto-approve

destroy: ## Destroy all resources
	@echo "${BLUE}Destroying resources...${NC}"
	terraform destroy

clean: ## Clean up downloaded files and Terraform state
	@echo "${BLUE}Cleaning up...${NC}"
	rm -rf downloads/
	rm -rf .terraform/
	rm -f terraform.tfstate terraform.tfstate.backup .terraform.lock.hcl

test: ## Run basic tests
	@echo "${BLUE}Testing Python script...${NC}"
	python3 -m py_compile scripts/moxfield_api.py
	@echo "${GREEN}Python syntax OK${NC}"

fmt: ## Format Terraform files
	@echo "${BLUE}Formatting Terraform files...${NC}"
	terraform fmt -recursive

validate: init ## Validate Terraform configuration
	@echo "${BLUE}Validating configuration...${NC}"
	terraform validate

examples: ## Show example configurations
	@echo "${BLUE}Example Configurations:${NC}"
	@echo ""
	@echo "${GREEN}1. Commander decks (popular):${NC}"
	@echo "   make apply-cmdr"
	@echo ""
	@echo "${GREEN}2. Historic Brawl with Affinity theme:${NC}"
	@echo "   make apply-hb"
	@echo ""
	@echo "${GREEN}3. Custom search:${NC}"
	@echo "   Edit terraform.tfvars, then: make apply"

# Preset configurations
apply-cmdr: ## Apply - Commander popular decks
	@cp examples/presets/commander-popular.tfvars terraform.tfvars 2>/dev/null || echo "Preset not found"
	@echo "${BLUE}Applying Commander preset...${NC}"
	terraform apply

apply-hb: ## Apply - Historic Brawl Affinity
	@cp examples/presets/historic-brawl-affinity.tfvars terraform.tfvars 2>/dev/null || echo "Preset not found"
	@echo "${BLUE}Applying Historic Brawl preset...${NC}"
	terraform apply

apply-recent: ## Apply - Recent updated decks
	@cp examples/presets/recent-updates.tfvars terraform.tfvars 2>/dev/null || echo "Preset not found"
	@echo "${BLUE}Applying Recent Updates preset...${NC}"
	terraform apply

reset: ## Reset to example configuration
	@echo "${BLUE}Resetting to example configuration...${NC}"
	@cp terraform.tfvars.example terraform.tfvars

status: ## Show current status
	@echo "${BLUE}Terraform Status:${NC}"
	@terraform show 2>/dev/null || echo "No state file found"
	@echo ""
	@echo "${BLUE}Downloaded Files:${NC}"
	@ls -la downloads/ 2>/dev/null || echo "No downloads yet"
