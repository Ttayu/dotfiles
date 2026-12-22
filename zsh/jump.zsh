# ^]: label jump inside the command line. Type a character; every occurrence gets a label
# (nearest first); type the label to put the cursor on that character. One occurrence: jump at once.

# _jump_targets BUFFER CURSOR CHAR: positions of CHAR (0-based, in characters), nearest to CURSOR first
_jump_targets() {
  local -a keyed; local i
  for (( i = 0; i < $#1; i++ )); do
    [[ ${1[i+1]} == $3 ]] && keyed+=("${(l:6::0:)$(( i > $2 ? i - $2 : $2 - i ))} $i")
  done
  print -r -- ${${(o)keyed}#* }
}

jump-to-char() {
  [[ -n $BUFFER ]] || return 0  # nothing typed: do nothing
  local c k labels=asdfghjklqwertyuiopzxcvbnm orig=$BUFFER i
  zle -R "jump: type a character (Esc: cancel)"
  read -k 1 c || return
  local -a t=($(_jump_targets $BUFFER $CURSOR $c)) hl=($region_highlight)
  case $#t in
    0) zle -M "jump: no '$c'"; return 0 ;;
    1) CURSOR=$t[1]; zle -R; return 0 ;;
  esac
  t=($t[1,$#labels])
  for (( i = 1; i <= $#t; i++ )); do
    BUFFER[t[i]+1]=$labels[i]
    region_highlight+=("$t[i] $(( t[i] + 1 )) fg=black,bg=yellow,bold")
  done
  zle -R "jump: type a label (Esc: cancel)"
  read -k 1 k
  BUFFER=$orig region_highlight=($hl)
  i=${labels[(ie)$k]}
  (( i <= $#t )) && CURSOR=$t[i]
  zle -R
}
zle -N jump-to-char
bindkey '^]' jump-to-char
