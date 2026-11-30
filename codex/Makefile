include ../vars.mk

.PHONY: configure configure-rules

configure:
	ln -sf $(CURDIR)/codex.sh $(ZSH_HOOKS_FOLDER)/codex.zsh
	mkdir -pv ~/.codex
	if [ -L ~/.codex/config.toml ] || [ ! -e ~/.codex/config.toml ]; then \
		cp $(CURDIR)/config.toml ~/.codex/config.toml.tmp && mv -f ~/.codex/config.toml.tmp ~/.codex/config.toml; \
	fi
	ln -sf $(CURDIR)/trust-repos.sh ~/.codex/trust-repos.sh
	$(MAKE) configure-rules
	ln -sfn $(CURDIR)/skills ~/.codex/skills

configure-rules:
	if [ -L ~/.codex/rules ]; then rm -f ~/.codex/rules; fi
	mkdir -pv ~/.codex/rules
	# Codex skips symlinked .rules files when loading policies.
	@if [ -f ~/.codex/rules/default.rules ] && ! cmp -s "$(CURDIR)/rules/default.rules" ~/.codex/rules/default.rules; then \
		backup=$$(mktemp ~/.codex/rules/default.rules.backup.XXXXXX) && \
		cp -p ~/.codex/rules/default.rules "$$backup" && \
		printf 'Saved previous rules in %s\n' "$$backup"; \
	fi
	install -m 644 "$(CURDIR)/rules/default.rules" ~/.codex/rules/default.rules
	@if [ -e ~/.codex/rules/dotfiles.rules ] || [ -L ~/.codex/rules/dotfiles.rules ]; then \
		backup=$$(mktemp ~/.codex/rules/dotfiles.rules.backup.XXXXXX) && \
		mv -f ~/.codex/rules/dotfiles.rules "$$backup" && \
		printf 'Archived previous rules in %s\n' "$$backup"; \
	fi
