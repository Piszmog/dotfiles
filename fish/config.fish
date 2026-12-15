# If using MacOS
fish_add_path /opt/homebrew/bin

source ~/.config/fish/alias.fish

# Fish syntax highlighting
set -g fish_color_autosuggestion 555 brblack
set -g fish_color_cancel -r
set -g fish_color_command --bold
set -g fish_color_comment red
set -g fish_color_cwd green
set -g fish_color_cwd_root red
set -g fish_color_end brmagenta
set -g fish_color_error brred
set -g fish_color_escape bryellow --bold
set -g fish_color_history_current --bold
set -g fish_color_host normal
set -g fish_color_match --background=brblue
set -g fish_color_normal normal
set -g fish_color_operator bryellow
set -g fish_color_param cyan
set -g fish_color_quote yellow
set -g fish_color_redirection brblue
set -g fish_color_search_match bryellow '--background=brblack'
set -g fish_color_selection white --bold '--background=brblack'
set -g fish_color_user brgreen
set -g fish_color_valid_path --underline

# Add custom tools to path
fish_add_path ~/tools
fish_add_path ~/.cargo/bin
fish_add_path /opt/homebrew/opt/openjdk/bin
fish_add_path ~/go/bin
fish_add_path ~/.local/bin
fish_add_path ~/.local/share/nvim/mason/bin

# Env Vars
set -gx GOPATH ~/go
# set -gx AWS_MFA_ARN <val>
set -gx XDG_CONFIG_HOME ~/.config
set -x CLAUDE_CONFIG_DIR ~/.config/claude
set -x PI_CODING_AGENT_DIR ~/.config/pi

if set -q GHOSTTY_RESOURCES_DIR
    source "$GHOSTTY_RESOURCES_DIR/shell-integration/fish/vendor_conf.d/ghostty-shell-integration.fish"
end

# Symlink ~/.claude to config dir for plugin discovery (upstream bug workaround)
if not test -L ~/.claude; and test -d ~/.config/claude
    ln -sf ~/.config/claude ~/.claude
end

set -g fish_greeting

if type -q starship
    starship init fish | source
end

if set -q REX_BIN_DIR
    fish_add_path --path --prepend --move $REX_BIN_DIR
end

# If using Homebrew and asdf
# source /opt/homebrew/opt/asdf/libexec/asdf.fish

# opam configuration
source /Users/randell/.opam/opam-init/init.fish >/dev/null 2>/dev/null; or true

# The next line updates PATH for the Google Cloud SDK.
if test -f '/Users/randell/google-cloud-sdk/path.fish.inc'
    source '/Users/randell/google-cloud-sdk/path.fish.inc'
end

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :
