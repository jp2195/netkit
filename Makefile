.PHONY: help check test go-versions

# Default target: an index derived from the recipes, so it cannot fall behind
# the targets it describes.
.DEFAULT_GOAL := help

help: ## Show this help
	@grep -hE '^[a-zA-Z0-9_-]+:.*?##' $(MAKEFILE_LIST) \
	 | awk -F':.*?## ' '{printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

check: ## Go gate: build every package, vet, gofmt, unit tests (RACE=1 for the race detector)
	@./scripts/go-check.sh

test: ## Full gate, as CI runs it: unit tests with the race detector
	go test ./... -race -count=1

go-versions: ## Fail if anything but go.mod's toolchain line sets the Go version
	@./scripts/check-go-versions.sh
