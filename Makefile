.PHONY: help fmt validate test clean

help:
	@echo "Available commands:"
	@echo "  make fmt       - Check Terraform formatting recursively"
	@echo "  make validate  - Validate production and staging Terraform configs"
	@echo "  make test      - Run pytest validation suite and cost threshold script"
	@echo "  make clean     - Remove local Terraform and Python cache files"

fmt:
	terraform fmt -check -recursive

validate:
	cd terraform/environments/production && terraform init -backend=false -input=false && terraform validate
	cd terraform/environments/staging && terraform init -backend=false -input=false && terraform validate

test:
	pytest -v

clean:
	rm -rf terraform/environments/production/.terraform terraform/environments/staging/.terraform .pytest_cache __pycache__ tests/__pycache__
	find . -type f -name "*.pyc" -delete
