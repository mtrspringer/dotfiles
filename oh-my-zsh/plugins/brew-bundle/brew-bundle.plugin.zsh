# Exports

# add brew executable directory to PATH
eval "$(/opt/homebrew/bin/brew shellenv)"
export PATH="/usr/local/sbin:$PATH"
# TODO: make this configurable
export HOMEBREW_BUNDLE_FILE=${DOTFILES_HOME}/install/Brewfile
export HOMEBREW_BUNDLE_FILE_GLOBAL=${DOTFILES_HOME}/install/Brewfile

# Aliases

alias bbi="brew bundle --global install"
alias bbch="brew bundle --global check"
alias bbcl="brew bundle --global cleanup"
alias bbd="brew bundle --global dump --formula --cask --tap --mas --vscode --go --npm --force"
alias bbe="brew bundle --global exec"
alias bbl="brew bundle --global list"
alias bbh="brew bundle --global --help"

# Functions

# Brew alias that automatically updates Brewfile after `brew install|uninstall`: https://github.com/Homebrew/brew/issues/3933
bru() {
  local dump_commands=('install' 'uninstall' 'update' 'upgrade' 'cleanup' 'autoremove') # Include all commands that should do a brew dump
  local main_command="${1}"

  brew ${@}

  for command in "${dump_commands[@]}"; do
    # TODO: make Brewfile location configurable
    [[ "${command}" == "${main_command}" ]] && bbd
  done
}
