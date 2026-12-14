SHELL := bash
.SHELLFLAGS := -euo pipefail -c
MAKEFLAGS += --warn-undefined-variables
.DELETE_ON_ERROR:

.DEFAULT_GOAL := test-container

.PHONY: build-image clean doctor help images test-container version

PROJECT_NAME := gnur
R_VERSION := $(shell awk -F= '/^ARG R_VERSION=/{print $$2; exit}' Dockerfile)
DOCKER ?= docker

BOLD := \033[1m
YELLOW := \033[33m
CYAN := \033[36m
RESET := \033[0m

help: ## Show this help message
	@printf '\nDefault goal: $(YELLOW)%s$(RESET)\n' '$(.DEFAULT_GOAL)'
	@awk 'BEGIN {FS = ":.*##"; printf "\n$(BOLD)Usage:$(RESET)\n  make $(CYAN)<target>$(RESET)\n\n$(BOLD)Targets:$(RESET)\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  $(CYAN)%-15s$(RESET) %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

build-image: ## Build the Docker image
	@$(DOCKER) build --build-arg R_VERSION=$(R_VERSION) \
		-t $(PROJECT_NAME):$(R_VERSION) \
		-t $(PROJECT_NAME):latest .

test-container: build-image ## Test the Docker image (sanity check)
	@mkdir -p public
	$(DOCKER) run --rm -v "$(CURDIR)":/workspace $(PROJECT_NAME):latest make.R test.Rmd public/test.html

images: ## List local images for this project
	@$(DOCKER) image ls $(PROJECT_NAME)

doctor: ## Show Docker context, builder, and project images
	@printf '== Docker context ==\n'
	@$(DOCKER) context show
	@printf '\n== Docker contexts ==\n'
	@$(DOCKER) context ls
	@printf '\n== Buildx builders ==\n'
	@$(DOCKER) buildx ls
	@printf '\n== Project images ==\n'
	@$(DOCKER) image ls $(PROJECT_NAME)

version: build-image ## Show container version
	@$(DOCKER) run --rm $(PROJECT_NAME):latest --version

clean: ## Remove generated files
	@rm -rf public
