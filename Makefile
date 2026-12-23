PYTHON ?= python3.13
VENV ?= .venv
POETRY ?= $(if $(wildcard $(VENV)/bin/poetry),$(VENV)/bin/poetry,poetry)
TESTPYPI_URL ?= https://test.pypi.org/legacy/
PUBLISH_ARGS ?=

.DEFAULT_GOAL := help
.PHONY: help venv install check build publish-test publish clean clean-venv

help: ## Show this help message
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

$(VENV)/bin/poetry:
	$(PYTHON) -m venv $(VENV)
	$(VENV)/bin/python -m pip install --upgrade pip poetry

venv: $(VENV)/bin/poetry ## Create virtual environment (.venv) and install Poetry

install: venv ## Install project dependencies into the virtual environment
	VIRTUAL_ENV=$(abspath $(VENV)) $(POETRY) install

check: ## Validate pyproject.toml configuration
	$(POETRY) check

build: clean check ## Build sdist and wheel packages into dist/
	$(POETRY) build

publish-test: build ## Build and publish package to TestPyPI (use POETRY_PYPI_TOKEN_TESTPYPI)
	$(POETRY) config repositories.testpypi $(TESTPYPI_URL)
	$(POETRY) publish --repository testpypi $(PUBLISH_ARGS)

publish: build ## Build and publish package to PyPI (use POETRY_PYPI_TOKEN_PYPI)
	$(POETRY) publish $(PUBLISH_ARGS)

clean: ## Remove build artifacts and distribution files
	rm -rf dist build *.egg-info src/*.egg-info

clean-venv: ## Remove the virtual environment
	rm -rf $(VENV)
