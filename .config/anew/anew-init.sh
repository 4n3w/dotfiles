export GPG_TTY=$(tty)
export XDG_CONFIG_HOME="$HOME/.config"
command -v nvim >/dev/null && export EDITOR=nvim

# Rose Pine colours for fzf: the main variant from github.com/rose-pine/fzf
# (dist/rose-pine.sh).
export FZF_DEFAULT_OPTS="
    --color=fg:#908caa,bg:#191724,hl:#ebbcba
    --color=fg+:#e0def4,bg+:#26233a,hl+:#ebbcba
    --color=border:#403d52,header:#31748f,gutter:#191724
    --color=spinner:#f6c177,info:#9ccfd8
    --color=pointer:#c4a7e7,marker:#eb6f92,prompt:#908caa"

alias k=kubectl
alias t=tanzu
alias python=python3
alias pip=pip3

alias gpra='git pull --rebase --autostash'
alias gs='git status'
alias gl='git config --global alias.gl "log --all --decorate --graph --format=\"%C(auto)%h%d %s %C(blue)(%an)%C(reset)\""'
alias gls='git log --all --decorate --graph --oneline'
alias vd='vimdiff'
alias tf='terraform'
alias tiru='terraform init --reconfigure --upgrade'
alias tp='terraform plan'
alias ta='terraform apply'
alias zz='z -'

# Replacements, only where the tool is installed: a server may lack some.
if command -v nvim >/dev/null; then
    alias vi=nvim
    alias vim=nvim
fi
if command -v bat >/dev/null; then
    alias batl='bat --paging=never'  # no pager for shorties
    alias batless='bat'  # with pager
    alias batp='bat -p'  # plain, no decorations
fi
if command -v eza >/dev/null; then
    alias ll='eza -lh --icons'
    alias la='eza -lah --icons'
    alias lt='eza --tree --icons'
else
    alias ll='ls -lh'
    alias la='ls -lah'
fi
command -v btop >/dev/null && alias top='btop'
command -v duf >/dev/null && alias df='duf'


gd() {
  if [ "$#" -eq 0 ]; then
    git diff
  else
    git diff "$*"
  fi
}

gcm-() {
  if [ "$#" -eq 0 ]; then
    git commit
  else
    git commit -m "$*"
  fi
}

# cdr DIR: cd to DIR, then keep descending while the directory holds a single
# entry that is a directory (src/main/java/...). Opt-in on purpose: it used to
# override cd, so it ran on every cd, in agent shells too, and while ls was
# aliased to eza it could hang there (eza reads paths from a non-tty stdin when
# given none). Pure zsh; stops at symlink cycles and at directories it can't enter.
cdr() {
    builtin cd "$@" || return
    emulate -L zsh                       # plain zsh semantics, whatever the shell's options
    [[ ${argv[-1]} == ..* ]] && return   # going up (.., -P .., -- ..): don't bounce back down

    local -a entries
    local -A seen
    seen[${PWD:A}]=1
    while entries=( *(DN) ); (( $#entries == 1 )) && [[ -d $entries[1] && -x $entries[1] ]]; do
        [[ -n ${seen[${entries[1]:A}]} ]] && break   # symlink cycle
        builtin cd -- ./$entries[1] || break   # ./ keeps CDPATH, - and +N out of it
        seen[${PWD:A}]=1
        print -r -- "→ $PWD"
    done
}

# zsh ships a cdr of its own (recent directories), and compinit points Tab for
# that name at zsh's _cdr, which runs cdr -l and so completes nothing here.
# Complete like cd instead. This needs compinit to have run already, as SDKMAN
# does before .zshrc sources this file; a compinit run later would undo it.
(( ${+functions[compdef]} )) && compdef _cd cdr

# y: yazi's shell wrapper, verbatim from its quick-start docs. Browse with yazi;
# when you quit, the shell stays in the directory you ended up in.
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}

gcm() {
    git status --short
    echo ''

    # Pick from recent commit messages or type new
    msg=$(git log --format=%s -n 20 | fzf --print-query --prompt="Commit message: " | tail -1)

    git commit -m "$msg"
}

gscm() {
    # Select files to add
    git status --short | fzf -m --preview 'git diff --color=always {2}' | awk '{print $2}' | xargs git add

    git status --short
    echo ''
    read "msg?Commit message: "
    git commit -m "$msg"
}

events_in_namespace(){
    k get events --sort-by=".lastTimestamp" -n $1
}

awscreds(){
    #!/bin/bash
    declare awsCreds=`pbpaste | sed 's/ export//'`
    declare output="[default]\n" # start with profile name, or adjust function to take a variable
    for line in $awsCreds; do
        output+="$line\n";
    done
    printf $output > ~/.aws/credentials
}

change_git_author(){
  git commit --amend --author="Author Name <email@address.com>" --no-edit
}

yaml() {
  #VALUE=$(yaml ~/my_yaml_file.yaml "['a_key']")
  python3 -c "import yaml;print(yaml.safe_load(open('$1'))$2)"
}

use(){
    kubectl config use-context $1
}

dw(){
    local current="$(kubectl config current-context)"
    local currentNamespace="$(kubectl config get-contexts "$current" | awk "/$current/ {print \$5}")"
    tanzu apps workload delete -f config/workload.yaml --namespace $currentNamespace --yes
}

aw(){
    local current="$(kubectl config current-context)"
    local currentNamespace="$(kubectl config get-contexts "$current" | awk "/$current/ {print \$5}")"
    tanzu apps workload apply -f config/workload.yaml --namespace $currentNamespace --yes
}

mergeConfigs(){
    # https://support.tools/post/merge_kubeconfig_files
    cp ~/.kube/config ~/.kube/config_bk && KUBECONFIG=~/.kube/config:$1 kubectl config view --flatten > ~/.kube/config_tmp && mv ~/.kube/config_tmp ~/.kube/config
}

set-hostname() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: set-hostname <hostname> [domain]"
    echo "Example: set-hostname macbook andrewnewdigate.net"
    return 1
  fi

  local short_name="$1"
  local domain="${2:-}"
  local fqdn="${short_name}"

  if [[ -n "$domain" ]]; then
    fqdn="${short_name}.${domain}"
  fi

  if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    echo "Setting macOS hostname to: $fqdn"
    sudo scutil --set HostName "$fqdn"
    sudo scutil --set LocalHostName "$short_name"
    sudo scutil --set ComputerName "$short_name"
    sudo dscacheutil -flushcache
    echo "Done! Restart your terminal for changes to take effect."
  elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    # Linux
    echo "Setting Linux hostname to: $fqdn"
    sudo hostnamectl set-hostname "$fqdn"
    # Update /etc/hosts
    sudo sed -i.bak "s/127.0.1.1.*/127.0.1.1\t$fqdn $short_name/" /etc/hosts
    echo "Done! Restart your terminal for changes to take effect."
  else
    echo "Unsupported OS: $OSTYPE"
    return 1
  fi
}

# mosh into a host and land in its "main" tmux session (created if missing).
# mosh keeps the connection alive across sleep and network changes, but it has
# no scrollback of its own and a dropped client leaves the shell orphaned, so
# tmux on the far end covers both. Extra arguments go to mosh: msh --ssh="ssh -p 2222" host
msh() {
  if [[ $# -eq 0 ]]; then
    echo "Usage: msh [mosh options] <host>"
    return 1
  fi

  # Remote hosts rarely have Ghostty's terminfo entry, and tmux refuses to
  # start without one. Ghostty's ssh integration only covers plain ssh.
  local term="$TERM"
  [[ "$term" == "xterm-ghostty" ]] && term="xterm-256color"

  # sshd runs remote commands with a bare PATH, which on a Mac leaves out
  # Homebrew, so neither mosh-server nor tmux would be found. The single quotes
  # keep $PATH for the remote shell to expand. Harmless on Linux hosts.
  local server='PATH="/opt/homebrew/bin:/usr/local/bin:$PATH" mosh-server'

  TERM="$term" mosh --server="$server" "$@" -- tmux new-session -A -s main
}

fix_mosh_server() {
  local fw='/usr/libexec/ApplicationFirewall/socketfilterfw'
  local mosh_sym="$(which mosh-server)"
  local mosh_abs="$(greadlink -f $mosh_sym)"

  sudo "$fw" --setglobalstate off
  sudo "$fw" --add "$mosh_sym"
  sudo "$fw" --unblockapp "$mosh_sym"
  sudo "$fw" --add "$mosh_abs"
  sudo "$fw" --unblockapp "$mosh_abs"
  sudo "$fw" --setglobalstate on
}

PATH=$PATH:$HOME/local/CLBlast-1.6.1-macos-x86_64/bin
