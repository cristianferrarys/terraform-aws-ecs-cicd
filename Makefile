COMPOSE   := docker compose -f local/docker-compose.yml
TF_LOCAL  := ./local/tf.sh
VARS      := -var-file=local/floci.tfvars
LOCAL_ENV := sandbox
AWSL      := AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 \
             aws --endpoint-url=http://localhost:4566

.PHONY: local-up local-down local-init local-plan local-apply local-destroy local-push local-check local-test

local-up: ## Start Floci and wait until it answers
	$(COMPOSE) up -d
	@for i in $$(seq 1 30); do \
		curl -sf http://localhost:4566/_localstack/health >/dev/null && echo "Floci ready" && exit 0; \
		sleep 2; \
	done; echo "Floci did not become ready" >&2; exit 1

local-down: ## Stop Floci and drop local state
	@# Floci starts containers outside compose (ECR registry, ECS tasks) attached to its
	@# network, and keeps pushed images in a named volume that would resurrect old repositories.
	@docker ps -aq --filter name=floci-aws- | xargs -r docker rm -f >/dev/null 2>&1 || true
	$(COMPOSE) down -v
	@docker volume rm floci-aws-ecr-registry-data >/dev/null 2>&1 || true
	rm -rf local/.state

local-init:
	$(TF_LOCAL) init -input=false
	$(TF_LOCAL) workspace select -or-create $(LOCAL_ENV)

local-plan: local-init
	$(TF_LOCAL) plan $(VARS)

local-apply: local-init
	$(TF_LOCAL) apply -auto-approve $(VARS)

local-destroy: local-init
	$(TF_LOCAL) destroy -auto-approve $(VARS)

local-push: ## Build local/sample-app, push it to Floci ECR and redeploy the service
	@repo=$$($(TF_LOCAL) output -raw ecr_repository_url) && \
	$(AWSL) ecr get-login-password | docker login -u AWS --password-stdin $${repo%%/*} && \
	docker build -t $$repo:latest local/sample-app && \
	for i in 1 2 3; do docker push $$repo:latest && break; \
		[ $$i -eq 3 ] && exit 1; echo "Push failed, registry may still be starting; retrying"; sleep 5; \
	done && \
	$(AWSL) ecs update-service --cluster $(LOCAL_ENV)-cluster --service $(LOCAL_ENV)-service \
		--force-new-deployment >/dev/null && \
	echo "Image pushed, new deployment triggered"

local-check: ## Show the ECS service counts and call the running task over HTTP
	@$(AWSL) ecs describe-services --cluster $(LOCAL_ENV)-cluster --services $(LOCAL_ENV)-service \
		--query 'services[].{desired:desiredCount,running:runningCount}' --output table
	@c=$$(docker ps -qf name=$(LOCAL_ENV)-task | head -1); \
	[ -n "$$c" ] || { echo "No running task container yet"; exit 1; }; \
	ip=$$(docker inspect $$c --format '{{(index .NetworkSettings.Networks "local_default").IPAddress}}'); \
	echo "Task container at http://$$ip:8000"; \
	curl -s -m 5 http://$$ip:8000/; echo

local-test: local-up ## Full cycle: start, apply, stop (state is in memory)
	$(MAKE) local-apply; status=$$?; $(MAKE) local-down; exit $$status
