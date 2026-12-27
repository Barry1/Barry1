#!/bin/sh
# CHECK
# beautysh --check pipxes.sh
# FORMAT
# shfmt --simplify --write pipxes.sh
# beautysh pipxes.sh
manualinstall() {
	pipx install archivebox
	pipx install argcomplete
	pipx install asv
	pipx install autopep8
	pipx install bandit
	pipx install beautysh
	pipx install black
	pipx install darker
	pipx install flake8
	pipx install flowmark
	pipx install flynt
	pipx install isort
	pipx install mbake
	pipx install mdformat
	pipx inject mdformat \
        	mdformat-beautysh \
		mdformat-config \
		mdformat-footnote \
		mdformat-gfm \
		mdformat-gfm-alerts \
		mdformat-mkdocs \
		mdformat-pyproject \
		mdformat-ruff \
		mdformat-simple-breaks \
		mdformat-tables \
		mdformat-toc \
		git+https://github.com/Barry1/mdformat-vba
		#mdformat-deflist \
		#mdformat-dollarmath \
		#mdformat-frontmatter \
	pipx install monkeytype
	pipx install mypy
	pipx inject mypy types-psutil
	pipx install openai-whisper
	pipx install git+https://github.com/Barry1/pandoc-mermaid_plotly-filter
	pipx install pandoc-mermaid-filter
	pipx install git+https://github.com/Barry1/pandoc-mermaid_plotly-filter
	pipx install poetry
	pipx install pumllint
	pipx install pre-commit
	pipx install pycodestyle
	pipx install pydocstyle
	pipx install pyflakes
	pipx install pylama
	pipx install pylint
	pipx install pylyzer
	pipx install pyperf
	pipx install pyproject-fmt
	pipx install pyre
	pipx install pyrefly
	pipx install pyright
	pipx install pytest
	pipx inject pytest pytest-asyncio pytest-bandit pytest-beartype pytest-colordots pytest-cov pytest-monkeytype pytest-mypy pytest-pyright pytest-sugar typeguard
	pipx install pytype
	pipx install pyupgrade
	pipx install rembg
	pipx install ruff
	pipx install sourcery
	pipx install ty
	pipx install ufmt
	pipx install vermin
	pipx install vulture
}

pipxexport() {
	pipx list --json >pipx_list.json
	echo "Exported pipx list to pipx_list.json"
}

pipximport() {
	if [ -f pipx_list.json ]; then
		echo "Importing pipx list from pipx_list.json"
		pipx install-all pipx_list.json
	else
		echo "pipx_list.json not found. Please run export first."
	fi
}

pipxupgrade() {
	pipx upgrade-all --include-injected
}
main() {
	if [ -z "$1" ]; then
		echo "No function specified. Available functions: manualinstall, pipxexport, pipximport, pipxupgrade"
		# else run the given function only
	else
		$1
	fi
}
main "$@"
