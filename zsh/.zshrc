# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH
# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
# Load shared and operating-system-specific settings from this repository.
_dotfiles_zsh_dir=${${(%):-%x}:A:h}
source "$_dotfiles_zsh_dir/.zshrc_aliases"
if [[ "$OSTYPE" == darwin* ]]; then
  source "$_dotfiles_zsh_dir/.zshrc_macos"
elif [[ -r "$HOME/.zshrc_linux_local" ]]; then
  source "$HOME/.zshrc_linux_local"
fi
unset _dotfiles_zsh_dir

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="robbyrussell"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
export NVM_DIR="$HOME/.nvm"
if [[ "$OSTYPE" == darwin* && -s /opt/homebrew/opt/nvm/nvm.sh ]]; then
  source /opt/homebrew/opt/nvm/nvm.sh
  [[ -s /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm ]] && source /opt/homebrew/opt/nvm/etc/bash_completion.d/nvm
elif [[ -s "$NVM_DIR/nvm.sh" ]]; then
  source "$NVM_DIR/nvm.sh"
  [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
fi



# Load Angular CLI autocompletion.
if (( $+commands[ng] && $+functions[compdef] )); then
  source <(ng completion script)
fi

## AIR
if (( $+commands[go] )); then
  export PATH="$PATH:$(go env GOPATH)/bin"
fi
## colors for iterm
case "$TERM" in
	xterm)
		color_prompt=yes
		;;
	screen)
		color_prompt=yes
		;;
	*256*)
		color_prompt=yes
		;;
esac

(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

[[ "$TERM_PROGRAM" == "kiro" ]] && (( $+commands[kiro] )) && . "$(kiro --locate-shell-integration-path zsh)"

export PATH=$PATH:~/.local/bin
export EDITOR="nvim"
export VISUAL="nvim"
bindkey -v
bindkey -M viins '^R' history-incremental-search-backward
bindkey -M emacs '^R' history-incremental-search-backward

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

_update_tmux_zsh_mode() {
  local mode

  case "${KEYMAP:-main}" in
    vicmd)
      mode="NORMAL"
      ;;
    main|viins)
      mode="INSERT"
      ;;
    *)
      mode="${KEYMAP:-INSERT}"
      ;;
  esac

  if [[ -n "$TMUX" ]] && command -v tmux >/dev/null 2>&1; then
    tmux set -gq @zsh_mode "$mode"
    tmux refresh-client -S >/dev/null 2>&1
  fi
}

repos-cd-widget() {
  local repo_dir

  repo_dir=$(
    find "$HOME/repos" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | fzf --height 40% --reverse --prompt="repos> "
  )

  if [[ -n "$repo_dir" ]]; then
    cd "$repo_dir" || return 1
    zle reset-prompt
  fi
}
zle -N repos-cd-widget

zle-line-init() {
  zle -K viins
  _update_tmux_zsh_mode
}
zle -N zle-line-init

zle-keymap-select() {
  _update_tmux_zsh_mode
}
zle -N zle-keymap-select

bindkey -M viins '^F' repos-cd-widget
bindkey -M emacs '^F' repos-cd-widget

new-gbranch() {
  if [ -z "$1" ]; then
    echo "Usage: new-gbranch <branch-name>"
    return 1
  fi

  git checkout -b "$1" && git push -u origin "$1"
}
