.DEFAULT_GOAL := verify
.PHONY: verify lint

lint:
	shellcheck scripts/*.sh tests/*.sh
	@for script in scripts/*.sh tests/*.sh; do bash -n "$$script" || exit; done

verify: lint
	bash tests/test-archive.sh
	bash tests/verify-fixture.sh
