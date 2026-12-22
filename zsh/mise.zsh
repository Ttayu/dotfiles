(( $+commands[mise] )) || return
if (( $+functions[zsh-defer] )); then
  zsh-defer -dmszpr -c 'eval "$(mise activate zsh)"'
else
  eval "$(mise activate zsh)"
fi
