# Makefile for Terraform deployment
SHELL := /bin/bash

# Terraform backend configuration
BACKEND_CONFIG_BUCKET := "doc-samples-tf-backend"
BACKEND_CONFIG_KEY := "terraform_state/python/fg-cts-login.tf"
BACKEND_CONFIG_REGION := "eu-de"
BACKEND_CONFIG_ENDPOINTS := "endpoints={s3=\"https://obs.eu-de.otc.t-systems.com\"}"

CURRENT_MAKEFILE := $(firstword $(MAKEFILE_LIST))

# IAC_TOOL can be set to "terraform" or "tofu" depending on which tool
# you want to use for deployment.
IAC_TOOL := terraform

# Target to reconfigure the Terraform backend
tf_reconfigure:
	$(IAC_TOOL) -chdir=terraform \
	  init -reconfigure \
	  -backend-config=$(BACKEND_CONFIG_ENDPOINTS) \
	  -backend-config="bucket=$(BACKEND_CONFIG_BUCKET)" \
	  -backend-config="key=$(BACKEND_CONFIG_KEY)" \
	  -backend-config="region=$(BACKEND_CONFIG_REGION)"

# Target to init the Terraform backend
tf_init:
	$(IAC_TOOL) -chdir=terraform \
	  init \
	  -backend-config=$(BACKEND_CONFIG_ENDPOINTS) \
	  -backend-config="bucket=$(BACKEND_CONFIG_BUCKET)" \
	  -backend-config="key=$(BACKEND_CONFIG_KEY)" \
	  -backend-config="region=$(BACKEND_CONFIG_REGION)"

# Target to generate and show the Terraform execution plan
tf_plan: 
	if [ ! -f "terraform/.terraform.lock.hcl" ]; then \
		$(MAKE) -f $(CURRENT_MAKEFILE) tf_init; \
	fi
	$(IAC_TOOL) -chdir=terraform \
	  plan \
		-var-file="variables.tfvars" 

# Target to apply Terraform configuration
tf_apply:
	if [ ! -f "terraform/.terraform.lock.hcl" ]; then \
		$(MAKE) -f $(CURRENT_MAKEFILE) tf_init; \
	fi
	$(IAC_TOOL) -chdir=terraform \
	  apply -auto-approve \
	  -var-file="variables.tfvars"

# Target to destroy all Terraform-managed resources
tf_destroy:
	$(IAC_TOOL) -chdir=terraform \
	  destroy -auto-approve \
		-var-file="variables.tfvars"

# create log stream index for functions log
# apply this after tf_apply once.
create_log_stream_index:
	@set -euo pipefail; \
	OTC_X_AUTH_TOKEN="$$(../utils/tokenFromUsername.sh)"; \
	LOG_GROUP_ID="$$( $(IAC_TOOL) -chdir=terraform output -raw MyLogGroup_ID)"; \
	LOG_STREAM_ID="$$( $(IAC_TOOL) -chdir=terraform output -raw MyLogStream_ID)"; \
	../utils/createLogStreamIndex.sh -t "$$OTC_X_AUTH_TOKEN" -g "$$LOG_GROUP_ID" -s "$$LOG_STREAM_ID"; \
	
.PHONY: tf_init tf_plan tf_apply tf_destroy create_log_stream_index
