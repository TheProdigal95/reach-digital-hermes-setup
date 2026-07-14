#!/usr/bin/env bash
# Public, credential-free launcher for the private Reach Digital Hermes stack.

set -euo pipefail

PROFILE_REPO="TheProdigal95/hermes-profile"
VAULT_REPO="TheProdigal95/vault"
PRINTING_PRESS_REPO="TheProdigal95/printing-press"

fail() {
  printf '\nERROR: %s\n' "$*" >&2
  exit 1
}

note() {
  printf '\n==> %s\n' "$*"
}

if [ "$(uname -s)" != "Darwin" ]; then
  fail "This launcher currently supports macOS only."
fi

REAL_USER_HOME="$(eval echo "~$(id -un)")"
export HOME="$REAL_USER_HOME"
# The command is commonly launched by an existing Hermes profile. Profile
# installation must resolve from the user's global ~/.hermes root, not inherit
# the caller profile's HERMES_HOME.
unset HERMES_HOME
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

if ! command -v git >/dev/null 2>&1; then
  xcode-select --install >/dev/null 2>&1 || true
  fail "macOS Command Line Tools were requested. Finish that installer, then run this same command again."
fi

if ! command -v brew >/dev/null 2>&1; then
  note "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi
command -v brew >/dev/null 2>&1 || fail "Homebrew is required but was not found after installation."

if ! command -v gh >/dev/null 2>&1; then
  note "Installing GitHub CLI"
  brew install gh
fi

if ! command -v hermes >/dev/null 2>&1; then
  note "Installing Hermes CLI"
  curl -fsSL https://hermes-agent.nousresearch.com/install.sh | bash
  export PATH="$HOME/.local/bin:$PATH"
fi
command -v hermes >/dev/null 2>&1 || fail "Hermes CLI was not found. Fully quit/reopen Terminal, then rerun this command."

if ! gh auth status >/dev/null 2>&1; then
  note "Sign in to the GitHub account approved for Reach Digital"
  gh auth login --hostname github.com --git-protocol https --web
fi
gh auth setup-git >/dev/null

note "Checking private Reach repository access"
missing=()
for repo in "$PROFILE_REPO" "$VAULT_REPO" "$PRINTING_PRESS_REPO"; do
  if gh repo view "$repo" --json nameWithOwner >/dev/null 2>&1; then
    printf '  ✓ %s\n' "$repo"
  else
    printf '  ✗ %s\n' "$repo"
    missing+=("$repo")
  fi
done
if [ "${#missing[@]}" -gt 0 ]; then
  fail "This GitHub account is not yet authorized for all private Reach repos. Ask the Reach maintainer to add this GitHub username, then rerun the same command."
fi

BASE_DIR="${REACH_SETUP_BASE_DIR:-$REAL_USER_HOME/.reach-digital}"
PROFILE_CHECKOUT="$BASE_DIR/hermes-profile"
mkdir -p "$BASE_DIR"

if [ -d "$PROFILE_CHECKOUT/.git" ]; then
  if [ -n "$(git -C "$PROFILE_CHECKOUT" status --porcelain)" ]; then
    fail "The local profile checkout has uncommitted changes: $PROFILE_CHECKOUT. Commit/stash them before updating."
  fi
  note "Updating private Reach profile"
  git -C "$PROFILE_CHECKOUT" pull --ff-only
elif [ -e "$PROFILE_CHECKOUT" ]; then
  fail "$PROFILE_CHECKOUT exists but is not a Git repository. Move it aside, then rerun."
else
  note "Cloning private Reach profile"
  gh repo clone "$PROFILE_REPO" "$PROFILE_CHECKOUT"
fi

note "Running the private Reach bootstrap"
export PROFILE_SOURCE="github.com/$PROFILE_REPO"
export VAULT_REPO="https://github.com/$VAULT_REPO.git"
export PRINTING_PRESS_REPO="https://github.com/$PRINTING_PRESS_REPO.git"
exec bash "$PROFILE_CHECKOUT/bootstrap.sh"
