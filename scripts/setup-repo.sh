#!/bin/bash
# Bexmedia repo setup: Mac and Linux launcher.
# Installs what the setup script needs (with your OK), then runs the same setup
# script Windows uses (setup-repo.ps1), so there is only one set of steps to maintain.
#
# Mac or Linux:  curl -fsSL https://raw.githubusercontent.com/BexmediaOrganisation/.github/main/scripts/setup-repo.sh | bash

SCRIPT_URL="https://raw.githubusercontent.com/BexmediaOrganisation/.github/main/scripts/setup-repo.ps1"

say()  { printf '%s\n' "$1"; }
fail() { printf '\n  \033[31mXX  %s\033[0m\n' "$1"; exit 1; }
good() { printf '  \033[32mOK  %s\033[0m\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Answers come from the keyboard, not from the download piped into this script.
ask() { printf '%s ' "$1"; read -r REPLY < /dev/tty; }

# Run a command as an administrator (Linux only).
admin() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }

# ---- Linux installs. Each returns 1 if it doesn't know how on this computer. ----
apt_get() { admin apt-get update -q && admin env DEBIAN_FRONTEND=noninteractive apt-get install -yq "$@"; }

linux_package() {
  if have apt-get; then apt_get "$1"
  elif have dnf; then admin dnf install -y "$1"
  else return 1; fi
}

# GitHub's own packages: https://github.com/cli/cli/blob/trunk/docs/install_linux.md
linux_gh() {
  if have apt-get; then
    keyring=/etc/apt/keyrings/githubcli-archive-keyring.gpg
    apt_get curl ca-certificates &&
    admin mkdir -p -m 755 /etc/apt/keyrings /etc/apt/sources.list.d &&
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | admin tee "$keyring" >/dev/null &&
    admin chmod go+r "$keyring" &&
    echo "deb [arch=$(dpkg --print-architecture) signed-by=$keyring] https://cli.github.com/packages stable main" |
      admin tee /etc/apt/sources.list.d/github-cli.list >/dev/null &&
    apt_get gh
  else linux_package gh; fi
}

# Microsoft's own packages cover Ubuntu and Debian on Intel/AMD. Snap covers most others.
linux_pwsh() {
  distro=$(. /etc/os-release 2>/dev/null; echo "${ID:-}")
  release=$(. /etc/os-release 2>/dev/null; echo "${VERSION_ID:-}")
  if have dpkg && [ "$(dpkg --print-architecture)" = amd64 ] && { [ "$distro" = ubuntu ] || [ "$distro" = debian ]; }; then
    deb=$(mktemp) &&
    curl -fsSL "https://packages.microsoft.com/config/$distro/$release/packages-microsoft-prod.deb" -o "$deb" &&
    admin dpkg -i "$deb" && rm -f "$deb" &&
    apt_get powershell
  elif have snap; then admin snap install powershell --classic
  else return 1; fi
}

# Check for a tool, and install it after asking: need <command> <name> <where to get it>
need() {
  if have "$1"; then good "$2 is installed"; return; fi
  if [ "$OS" = Mac ] && ! have brew; then
    fail "$2 isn't installed, and neither is Homebrew. Install Homebrew from https://brew.sh, then run this again."
  fi
  ask "$2 isn't installed. Install it now? (y/n)"
  [ "$REPLY" = "y" ] || fail "Stopped. Install $2, then run this again."
  # Keep the installers away from this script, which is still being read from the download.
  if [ "$OS" = Mac ]; then
    case "$1" in pwsh) brew install powershell ;; *) brew install "$1" ;; esac
  else
    case "$1" in pwsh) linux_pwsh ;; gh) linux_gh ;; *) linux_package "$1" ;; esac
  fi < /dev/null
  hash -r
  [ -d /snap/bin ] && PATH="$PATH:/snap/bin"
  have "$1" || fail "Couldn't install $2 on this computer. Install it from $3, then run this again."
  good "$2 installed"
}

main() {
  case "$(uname -s)" in
    Darwin) OS=Mac ;;
    Linux)  OS=Linux ;;
    *) fail "This is for Mac and Linux. On Windows, open PowerShell and paste: irm $SCRIPT_URL | iex" ;;
  esac

  say ""
  say "Bexmedia repo setup ($OS)"
  say "Checking this computer has what the setup script needs."
  say ""

  if [ "$OS" = Mac ]; then
    have git || fail "Git isn't installed. Run: xcode-select --install   Then run this again."
    good "Git is installed"
  else
    need git "Git" "https://git-scm.com/downloads/linux"
  fi
  need pwsh "PowerShell" "https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-linux"
  need gh "The GitHub CLI" "https://github.com/cli/cli/blob/trunk/docs/install_linux.md"
  # On Linux, PowerShell uses xclip to read the release key from the clipboard.
  [ "$OS" = Mac ] || need xclip "xclip (used to read the clipboard)" "your package manager"

  # Hand over to the same setup script Windows uses.
  exec pwsh -NoProfile -Command "irm '$SCRIPT_URL' | iex" < /dev/tty
}

# Last, so nothing runs until the whole script has downloaded.
main
