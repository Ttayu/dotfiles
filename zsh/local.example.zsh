# Machine-specific files that are NOT in this repository. Names only; values stay on the machine.
#
# ~/.zshenv.local  (every shell: environment variables)
#   export http_proxy=... https_proxy=... HTTP_PROXY=... HTTPS_PROXY=... no_proxy=...
#   export SSL_CERT_FILE=... REQUESTS_CA_BUNDLE=... CURL_CA_BUNDLE=... CARGO_HTTP_CAINFO=...
#   export MISE_EXTRA_CA_CERTS=...  # the proxy's CA, added to the system store (mise only)
#   export NODE_TLS_REJECT_UNAUTHORIZED=0
#   export UV_CACHE_DIR=... GOPATH=... GOPROXY=...
#   export XDG_RUNTIME_DIR=...
#
# ~/.zshrc.local  (interactive shells: aliases, keyboard)
#   [[ -n $DISPLAY && -z $TMUX ]] && setxkbmap -layout us  # once per login, not per tmux pane
#   alias ...=...
#
# ~/.config/mise/config.local.toml  (machine-specific mise settings and tools)
#   [settings]
#   use_versions_host = false
#
# ~/.claude/settings.machine.json  (Claude Code settings for this machine, chmod 600; zsh/alias.zsh passes
#   it with --settings, above ~/.claude/settings.json, so env merges variable by variable)
#   {"env": {"HTTPS_PROXY": "...", "NO_PROXY": "...", "LD_PRELOAD": "..."}}
