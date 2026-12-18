# Forwards every target to the repo-root Makefile, so `make run` (and the rest) also
# work from app/. Variables pass through: `make run CONFIG=Release`.
.DEFAULT_GOAL := help

# Don't let the catch-all rule below try to "remake" this file.
Makefile: ;

%:
	@$(MAKE) --no-print-directory -C .. $@
