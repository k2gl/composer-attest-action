.DEFAULT_GOAL := verify
.PHONY: verify

verify:
	@for script in scripts/*.sh; do bash -n "$$script" || exit; done
	bash scripts/test-archive.sh
	bash scripts/verify-fixture.sh
