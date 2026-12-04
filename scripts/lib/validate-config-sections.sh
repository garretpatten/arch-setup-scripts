#!/usr/bin/env bash
# Shared config validation sections used by validate-config*.sh.
# Sourcing scripts are expected to source validate-common.sh first.

validate_config_dotfiles() {
    section 'Dotfiles'
    check_clone_path dotfiles-nvim "$HOME/.config/nvim"
    check_clone_path dotfiles-fastfetch "$HOME/.config/fastfetch"
    check_clone_path dotfiles-btop "$HOME/.config/btop"
    check_clone_path dotfiles-zellij "$HOME/.config/zellij"
    check_clone_path dotfiles-tmux "$HOME/.config/tmux"
    check_clone_path dotfiles-oh-my-posh "$HOME/.config/oh-my-posh"
    check_clone_path dotfiles-zsh "$HOME/.config/zsh"
    check_clone_path dotfiles-zsh-arch "$HOME/.config/zsh/arch.zsh"
    check_path dotfiles-ghostty-entry "$HOME/.config/ghostty/config"
    check_clone_path dotfiles-ghostty-themes "$HOME/.config/ghostty/themes"
    if grep -q "config/ghostty/base.conf" "$HOME/.config/ghostty/config" 2>/dev/null; then
        pass dotfiles-ghostty-includes 'entry config-file-includes the clone base'
    else
        fail dotfiles-ghostty-includes 'expected config-file base.conf in ~/.config/ghostty/config'
    fi
    check_clone_path dotfiles-opencode-agents "$HOME/.config/opencode/AGENTS.md"
    check_clone_path dotfiles-opencode-commands "$HOME/.config/opencode/commands"
    check_clone_path dotfiles-opencode-jsonc "$HOME/.config/opencode/opencode.jsonc"
    check_clone_path dotfiles-opencode-skills "$HOME/.config/opencode/skills"
    check_clone_path dotfiles-opencode-cli "$HOME/.config/opencode/cli.json"
    check_clone_path zshrc "$HOME/.zshrc"
    check_clone_path zshenv "$HOME/.zshenv"
    check_clone_path vimrc "$HOME/.vimrc"
}

validate_config_package_cooldowns() {
    section 'Package cooldowns'
    check_clone_path npmrc-link "$HOME/.npmrc"
    check_clone_path cargo-config-link "$HOME/.cargo/config.toml"
    check_file_contains npm-cooldown "$HOME/.npmrc" 'min-release-age=7'
    check_file_contains cargo-cooldown "$HOME/.cargo/config.toml" 'global-min-publish-age = "7 days"'
    check_file_contains pip-cooldown "$HOME/.config/pip/pip.conf" 'uploaded-prior-to'
    check_file_contains uv-cooldown "$HOME/.config/uv/uv.toml" 'exclude-newer'
}

validate_config_tmux() {
    section 'Tmux'
    check_path tmux-tpm "$HOME/.tmux/plugins/tpm/tpm"
    check_path tmux-plugin-resurrect "$HOME/.tmux/plugins/tmux-resurrect"
    check_path tmux-plugin-continuum "$HOME/.tmux/plugins/tmux-continuum"
    check_clone_path tmux-config "$HOME/.config/tmux/tmux.conf"
    if [[ -e "$HOME/.tmux.conf" ]]; then
        fail tmux-shim-retired "$HOME/.tmux.conf should not exist"
    else
        pass tmux-shim-retired 'tmux reads ~/.config/tmux/tmux.conf'
    fi
}

validate_config_home() {
    section 'Home layout'
    check_path screenshots-dir "$HOME/Pictures/Screenshots"
    check_path projects-personal "$HOME/Projects/personal"
    check_path hacking-dir "$HOME/Hacking"
}

validate_config_git() {
    section 'Git'
    credential_helper="/usr/bin/git-credential-libsecret"
    check_path git-credential-libsecret "$credential_helper"
    if git config --global --get credential.helper 2>/dev/null | grep -Fq "$credential_helper"; then
        pass git-credential-helper 'ready for next commit (name and PAT at push)'
    else
        fail git-credential-helper "git config --global credential.helper $credential_helper"
    fi
}

validate_config_ufw() {
    if sudo ufw status 2>/dev/null | grep -qi 'Status: active'; then
        pass ufw-active 'ufw enabled'
    else
        fail ufw-active 'ufw status active'
    fi
}

validate_config_system_core() {
    check_path logind-lid /etc/systemd/logind.conf.d/50-lid.conf
    check_path sysctl-keepalive /etc/sysctl.d/99-tcp-keepalive.conf
}

validate_config_system() {
    section 'System'
    validate_config_ufw
    validate_config_system_core
}
