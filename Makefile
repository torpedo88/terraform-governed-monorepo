.PHONY: fmt validate lint plan-dev plan-staging plan-prod apply-dev apply-staging apply-prod

ENVIRONMENTS := dev staging prod

fmt:
	terraform fmt -recursive

validate: $(addprefix validate-,$(ENVIRONMENTS))

validate-%:
	cd environments/$* && terraform init -backend=false && terraform validate

lint: $(addprefix lint-,$(ENVIRONMENTS))

lint-%:
	cd environments/$* && tflint --config="$$(pwd)/../../.tflint.hcl"

policy-check-%:
	cd environments/$* && \
		terraform plan -out=tfplan && \
		terraform show -json tfplan > tfplan.json && \
		conftest test tfplan.json -p ../../policies/ --all-namespaces && \
		rm -f tfplan tfplan.json

plan-dev:
	cd environments/dev && terraform init && terraform plan

plan-staging:
	cd environments/staging && terraform init && terraform plan

plan-prod:
	cd environments/prod && terraform init && terraform plan

apply-dev:
	cd environments/dev && terraform init && terraform apply

apply-staging:
	cd environments/staging && terraform init && terraform apply

apply-prod:
	cd environments/prod && terraform init && terraform apply

init-%:
	cd environments/$* && terraform init

clean:
	find environments -name ".terraform" -type d -exec rm -rf {} + 2>/dev/null || true
	find environments -name "*.tfplan" -delete 2>/dev/null || true
	find environments -name "tfplan.json" -delete 2>/dev/null || true
