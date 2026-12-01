COMPOSE  := docker compose -f local/docker-compose.yml
TF_LOCAL := ./local/tf.sh
VARS     := -var-file=local/floci.tfvars

.PHONY: local-up local-down local-init local-plan local-apply local-destroy local-test

local-up: ## Start Floci and wait until it answers
	$(COMPOSE) up -d
	@for i in $$(seq 1 30); do \
		curl -sf http://localhost:4566/_localstack/health >/dev/null && echo "Floci ready" && exit 0; \
		sleep 2; \
	done; echo "Floci did not become ready" >&2; exit 1

local-down: ## Stop Floci and drop local state
	@# Floci starts the ECR registry sidecar outside compose, attached to its network.
	-docker rm -f floci-aws-ecr-registry >/dev/null 2>&1
	$(COMPOSE) down -v
	rm -rf local/.state

local-init:
	$(TF_LOCAL) init -input=false
	$(TF_LOCAL) workspace select -or-create local

local-plan: local-init
	$(TF_LOCAL) plan $(VARS)

local-apply: local-init
	$(TF_LOCAL) apply -auto-approve $(VARS)

local-destroy: local-init
	$(TF_LOCAL) destroy -auto-approve $(VARS)

local-test: local-up ## Full cycle: start, apply, stop (state is in memory)
	$(MAKE) local-apply; status=$$?; $(MAKE) local-down; exit $$status
