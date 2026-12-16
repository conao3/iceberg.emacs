EMACS ?= emacs

.PHONY: check test compile
check: test compile

test:
	$(EMACS) -Q --batch -L . -l test/iceberg-theme-test.el -f ert-run-tests-batch-and-exit

compile:
	@set -eu; \
	  build_dir=$$(mktemp -d ./.iceberg-check.XXXXXX); \
	  trap 'rm -rf "$$build_dir"' EXIT HUP INT TERM; \
	  cp iceberg-theme.el "$$build_dir/"; \
	  $(EMACS) -Q --batch --eval '(setq byte-compile-error-on-warn t)' \
	    -f batch-byte-compile "$$build_dir/iceberg-theme.el"; \
	  $(EMACS) -Q --batch -L "$$build_dir" -l iceberg-theme.elc \
	    --eval "(unless (featurep 'iceberg-theme) (error \"Compiled theme did not load\"))"
