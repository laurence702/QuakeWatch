.PHONY: help lint test verify

help:
	@echo "make lint    ruff"
	@echo "make test    pytest"
	@echo "make verify  lint and test"

lint:
	ruff check src tests

test:
	python -m pytest -q

verify: lint test
