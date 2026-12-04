#!/bin/bash
# Shared setup for the bats unit tests. Load with: load helpers/setup
# or, from a nested suite: load ../helpers/setup

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "$TESTS_DIR/.." && pwd)"
FIXTURES_DIR="$TESTS_DIR/fixtures"
REAL_SCRIPTS_DIR="$REPO_ROOT/src/scripts"
# Snapshot the real home before tests redirect HOME into the sandbox.
REAL_HOME="${HOME}"
export TESTS_DIR REPO_ROOT FIXTURES_DIR REAL_SCRIPTS_DIR

# bats-support, bats-assert and bats-file live in different places depending on
# how they were installed (bats-action, scripts/install-bats.sh, ~/.local).
BATS_LIB_PATH="${BATS_LIB_PATH:+$BATS_LIB_PATH:}${REPO_ROOT}/.tools:/usr/lib:/usr/local/lib:/usr/lib/bats:/opt/homebrew/lib:${REAL_HOME}/.local/lib"
export BATS_LIB_PATH

common_setup() {
    # run --separate-stderr needs bats >= 1.5.0.
    bats_require_minimum_version 1.5.0
    bats_load_library bats-support
    bats_load_library bats-assert
    bats_load_library bats-file

    SANDBOX="$(mktemp -d "${BATS_TMPDIR:-/tmp}/arch-setup-tests.XXXXXX")"
    export SANDBOX
    export HOME="$SANDBOX/home"
    mkdir -p "$HOME"

    # Isolated git config so fixture repos do not use host signing settings.
    export GIT_CONFIG_GLOBAL="$SANDBOX/gitconfig"
    export GIT_CONFIG_SYSTEM=/dev/null
    git config --file "$GIT_CONFIG_GLOBAL" user.email "test@example.com"
    git config --file "$GIT_CONFIG_GLOBAL" user.name "Test"
    git config --file "$GIT_CONFIG_GLOBAL" commit.gpgsign false
    git config --file "$GIT_CONFIG_GLOBAL" tag.gpgsign false
    git config --file "$GIT_CONFIG_GLOBAL" init.defaultBranch master

    export PROJECT_ROOT="$SANDBOX/project"
    export TEMP_DIR="$SANDBOX/tmp"
    mkdir -p "$PROJECT_ROOT" "$TEMP_DIR"
}

common_teardown() {
    if [[ -n "${SANDBOX:-}" && -d "$SANDBOX" ]]; then
        rm -rf "$SANDBOX"
    fi
}

# Create a git repo at $1 with two commits. Optional $2 is the branch name
# (default: master). If $3 is "origin", add a local bare remote and fetch it
# so refs/remotes/origin/<branch> exists.
init_git_repo() {
    local work="$1"
    local branch="${2:-master}"
    local with_origin="${3:-}"
    mkdir -p "$work"
    git init -q "$work"
    printf 'first\n' >"$work/README"
    git -C "$work" add README
    git -C "$work" commit -q -m "first"
    git -C "$work" branch -q -M "$branch"
    printf 'second\n' >"$work/README"
    git -C "$work" add README
    git -C "$work" commit -q -m "second"

    if [[ "${with_origin}" == "origin" ]]; then
        local bare="${work}.git"
        git clone -q --bare "$work" "$bare"
        git -C "$work" remote add origin "$bare"
        git -C "$work" fetch -q origin
    fi
}
