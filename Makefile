# setup-amber-odin is a composite GitHub Action: action.yml is the whole
# artefact, so there is nothing to build. This exists for the suite's shared
# git targets; see amberlinux-apt/docs/PACKAGING.md for the contract.
# project.toml names the packages the checks need and the steps `make ci` runs.

.PHONY: check push lint

# targets: no test (action.yml is the whole artefact; `check` parses it and CI consumers exercise it)
# targets: no clean (nothing is built, so nothing is left to remove)

# The action is YAML; the only thing that can be wrong before a run is the syntax. The system's
# python3 is named by its path: python3-yaml is its package, and another python3 first on the
# PATH has no yaml module.
check: ## parse action.yml
	/usr/bin/python3 -c "import sys,yaml; yaml.safe_load(open('action.yml'))" && echo "action.yml OK"

push: ## push main to origin
	git push "$(REMOTE)" "$(BRANCH)"

# house-rules' check-example-hosts runs where house-rules is there, in the folder HOUSE_ROOT
# names (mise sets it on a development machine); house-rules is private, so a clone outside the
# house and the public runner go without it, saying so.
lint: ## shellcheck any shell scripts, house-rules' check-example-hosts
	$(call house_check,check-example-hosts $(CURDIR))
	@if command -v shellcheck >/dev/null; then \
		git ls-files | while read -r f; do \
			case "$$f" in *.sh|*.bash) echo "$$f";; \
			*) head -1 "$$f" 2>/dev/null | grep -q '^#!.*sh' && echo "$$f";; esac; \
		done | xargs -r shellcheck --severity=warning && echo "shellcheck OK"; \
	else echo "shellcheck not installed, skipping (apt install shellcheck)"; fi

# The house's shared targets (setup, ci, force-push), from house/, a copy of house-rules'
# scripts/binding/house.mk: this repository is public, and its runner has no house-rules. The
# packages, and the steps CI runs, are project.toml's.
include house/house.mk
