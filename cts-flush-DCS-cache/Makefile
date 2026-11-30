# Makefile for Terraform deployment
SHELL := /bin/bash

# Terraform backend configuration
BACKEND_CONFIG_BUCKET := "doc-samples-tf-backend"
BACKEND_CONFIG_KEY := "terraform_state/python/fg-cts-flush-DCS-cache.tf"
BACKEND_CONFIG_REGION := "eu-de"
BACKEND_CONFIG_ENDPOINTS := "endpoints={s3=\"https://obs.eu-de.otc.t-systems.com\"}"

CURRENT_MAKEFILE := $(firstword $(MAKEFILE_LIST))

# IAC_TOOL can be set to "terraform" or "tofu" depending on which tool
# you want to use for deployment.
IAC_TOOL := terraform

SUBDIRS = fn_dependencies fn_dcs_flush fn_dcs_get fn_dcs_set

# Target to create packages for all subdirectories containing function code
create_packages:
	@for dir in $(SUBDIRS); do \
		cd $$dir && make create_package; \
		cd ..; \
	done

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
tf_apply: create_packages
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

# create log stream indices for DCS functions log
# apply this after tf_apply once.
create_log_stream_index:
	# getting Token for authentication from Username/Password...
	$(eval OTC_X_AUTH_TOKEN := $(shell ../utils/tokenFromUsername.sh))
	$(eval LOG_GROUP_ID := $(shell $(IAC_TOOL) -chdir=terraform output -raw LOG_GROUP_ID))
	$(eval LOG_STREAM_ID := $(shell $(IAC_TOOL) -chdir=terraform output -raw LOG_STREAM_FN_DCS_FLUSH_ID))	
	@bash ../utils/createLogStreamIndex.sh $(OTC_X_AUTH_TOKEN) $(LOG_GROUP_ID) $(LOG_STREAM_ID)
	$(eval LOG_STREAM_ID := $(shell $(IAC_TOOL) -chdir=terraform output -raw LOG_STREAM_FN_DCS_GET_ID))	
	@bash ../utils/createLogStreamIndex.sh $(OTC_X_AUTH_TOKEN) $(LOG_GROUP_ID) $(LOG_STREAM_ID)
	$(eval LOG_STREAM_ID := $(shell $(IAC_TOOL) -chdir=terraform output -raw LOG_STREAM_FN_DCS_SET_ID))	
	@bash ../utils/createLogStreamIndex.sh $(OTC_X_AUTH_TOKEN) $(LOG_GROUP_ID) $(LOG_STREAM_ID)
	
#########################################################################################
# Test targets for the DCS functions
#########################################################################################
test_get:
	$(eval FG_URN := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_GET_URN))
	$(eval FG_VERSION := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_GET_VERSION))
	@printf '%s' '{}' | bash ../utils/invokeFG.sh $(FG_URN):$(FG_VERSION)

test_set:
	$(eval FG_URN := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_SET_URN))
	$(eval FG_VERSION := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_SET_VERSION))
	@printf '%s' '{}' | bash ../utils/invokeFG.sh $(FG_URN):$(FG_VERSION)

test_flush:
	$(eval FG_URN := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_FLUSH_URN))
	$(eval FG_VERSION := $(shell $(IAC_TOOL) -chdir=terraform output -raw FN_DCS_FLUSH_VERSION))
	@set -o pipefail; \
	FUNCTION_NAME=py-cts-flush-dcs-cache_fn_dcs_set \
	TEST_USER_NAME=testuser \
	TEST_USER_ID=1a \
	envsubst < resources/event.json | \
	bash ../utils/invokeFG.sh $(FG_URN):$(FG_VERSION)

.PHONY: create_packages tf_init tf_plan tf_apply tf_destroy test_get test_set test_flush create_log_stream_index
