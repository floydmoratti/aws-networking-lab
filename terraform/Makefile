
TF_VAR_FILE ?= config.tfvars

.PHONY: login validate plan apply destroy

login:
	aws sso login --profile $(AWS_PROFILE)

verify:
	aws sts get-caller-identity --profile $(AWS_PROFILE)


# Terraform
plan:
	terraform plan -var-file=$(TF_VAR_FILE)

apply:
	terraform apply -var-file=$(TF_VAR_FILE)

destroy:
	terraform destroy -var-file=$(TF_VAR_FILE)

