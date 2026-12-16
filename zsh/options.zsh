# Options and history. Sourced synchronously, before plugins.
: ${HISTFILE:=$HOME/.zsh_history}  # the environment may override it (tests)
HISTSIZE=100000
SAVEHIST=100000

# 打った時点でファイルに書く。他の shell の分は取り込まない (↑ は自 pane だけ。Ctrl-R は history.zsh)
setopt extended_history inc_append_history
# 重複を記録しない
setopt hist_find_no_dups
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_reduce_blanks
# ディレクトリ名の補完で末尾の/を自動的に付加
setopt auto_param_slash
# ファイル名の展開でディレクトリにマッチした場合末尾に/を付加
setopt mark_dirs
# 補完キー連打で順に補完候補を自動で補完
setopt auto_menu
# 括弧の対応などを自動的に補完
setopt auto_param_keys
# ＝以降も補完がきく
setopt magic_equal_subst
# 語の途中でカーソル位置で補完
setopt complete_in_word
# cdを使わずに移動
setopt auto_cd
setopt auto_pushd
setopt pushd_ignore_dups
# 補完候補が複数あるときに一覧表示
setopt auto_list
# 補完候補が複数あるときに自動的に一覧表示
setopt auto_menu
setopt no_beep
setopt nonomatch
setopt no_flow_control
bindkey -e
