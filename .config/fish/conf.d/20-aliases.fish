# ==================================================
# Aliases
# ==================================================

# Cleaning up home folder / tool configuration
alias yarn 'command yarn --use-yarnrc "$XDG_CONFIG_HOME/yarn/config"'
function wget
    command wget --hsts-file="$XDG_CACHE_HOME/wget-hsts" $argv
end

# TeX Live
alias tlinstall 'sudo /usr/local/texlive/2026/bin/x86_64-linux/tlmgr install'
alias tlup 'sudo /usr/local/texlive/2026/bin/x86_64-linux/tlmgr update --all'
alias tllist 'sudo /usr/local/texlive/2026/bin/x86_64-linux/tlmgr update --list'

# Dotfiles
alias dots '/usr/bin/git --git-dir=$HOME/.dots/ --work-tree=$HOME'

# Everyday tools
alias v nvim
alias yy yazi
alias cat bat
alias ff 'clear && fastfetch'
alias ve sudoedit
alias mkdir 'command mkdir -p'
alias ping 'command ping -c 10'
alias less 'command less -R'
alias cls clear
alias reboot 'systemctl reboot'
alias dmesg 'sudo -v; and sudo dmesg --color=always | less'
alias grep 'command grep --color=auto'
alias ls 'eza --colour=always --git --no-filesize --icons=always --no-time --no-user --no-permissions --group-directories-first'

# Gaming
alias umugame 'mangohud gamemoderun umu-run --config "$XDG_CONFIG_HOME/umu/config.toml"'

# Optional Canon printer
# alias cjob 'captstatusui -P LBP6020 -e'
