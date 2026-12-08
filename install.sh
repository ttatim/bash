#!/usr/bin/env bash
#
# Linux Essentials Installer
# Detects the Linux distribution and installs essential applications for work and development.
#
# Supported distributions:
#   - Debian-based (Debian, Ubuntu, Linux Mint, Pop!_OS, etc.)
#   - Red Hat-based (Fedora, RHEL, CentOS, Rocky Linux, AlmaLinux)
#   - openSUSE
#   - Arch-based (Arch Linux, Manjaro, EndeavourOS)
#
# Essential packages include:
#   - Google Chrome
#   - Geany
#   - Git, curl, wget
#   - Build tools
#   - Common utilities (htop, vim, nano, unzip, etc.)
#   - LibreOffice, VLC, Firefox (where available)
#
# Usage:
#   sudo ./install.sh
#
# License: Apache License 2.0
#

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log() {
    echo -e "${GREEN}[INFO]${NC} $*"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $*"
}

error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
    exit 1
}

info() {
    echo -e "${BLUE}[INFO]${NC} $*"
}

# Global variables
DISTRO_ID=""
DISTRO_NAME=""
PKG_MANAGER=""
ARCH=""

detect_architecture() {
    ARCH=$(uname -m)
    case "$ARCH" in
        x86_64|amd64)
            ARCH="amd64"
            ;;
        aarch64|arm64)
            ARCH="arm64"
            warn "ARM architecture detected. Some packages (like Chrome) may not be available."
            ;;
        *)
            warn "Unsupported architecture: $ARCH. Proceeding with caution."
            ;;
    esac
    log "Architecture: $ARCH"
}

detect_distro() {
    if [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        DISTRO_ID="${ID:-unknown}"
        DISTRO_NAME="${PRETTY_NAME:-$DISTRO_ID}"
        DISTRO_LIKE="${ID_LIKE:-}"
    else
        error "Cannot detect Linux distribution (/etc/os-release not found)."
    fi

    case "$DISTRO_ID" in
        ubuntu|debian|linuxmint|pop|elementary|zorin|kali|raspbian|parrot)
            PKG_MANAGER="apt"
            ;;
        fedora|rhel|centos|rocky|almalinux|ol|scientific)
            PKG_MANAGER="dnf"
            ;;
        opensuse*|suse|sles)
            PKG_MANAGER="zypper"
            ;;
        arch|manjaro|endeavouros|garuda)
            PKG_MANAGER="pacman"
            ;;
        *)
            if echo "$DISTRO_LIKE" | grep -qiE "debian|ubuntu"; then
                PKG_MANAGER="apt"
            elif echo "$DISTRO_LIKE" | grep -qiE "rhel|fedora|centos"; then
                PKG_MANAGER="dnf"
            elif echo "$DISTRO_LIKE" | grep -qi "arch"; then
                PKG_MANAGER="pacman"
            elif echo "$DISTRO_LIKE" | grep -qi "suse"; then
                PKG_MANAGER="zypper"
            else
                error "Unsupported distribution: $DISTRO_NAME (ID: $DISTRO_ID)"
            fi
            ;;
    esac

    log "Detected distribution: $DISTRO_NAME"
    log "Package manager: $PKG_MANAGER"
}

check_root() {
    if [ "$EUID" -ne 0 ]; then
        error "This script must be run as root or with sudo."
    fi
}

update_system() {
    log "Updating package database..."
    case "$PKG_MANAGER" in
        apt)
            apt-get update -y
            ;;
        dnf)
            dnf check-update -y || true
            ;;
        zypper)
            zypper refresh
            ;;
        pacman)
            pacman -Sy --noconfirm
            ;;
    esac
}

install_packages() {
    local packages=("$@")
    if [ ${#packages[@]} -eq 0 ]; then
        return
    fi
    log "Installing packages: ${packages[*]}"
    case "$PKG_MANAGER" in
        apt)
            apt-get install -y "${packages[@]}"
            ;;
        dnf)
            dnf install -y "${packages[@]}"
            ;;
        zypper)
            zypper install -y "${packages[@]}"
            ;;
        pacman)
            pacman -S --noconfirm --needed "${packages[@]}"
            ;;
    esac
}

install_common_tools() {
    log "Installing common tools and utilities..."

    local common=(
        git
        curl
        wget
        htop
        vim
        nano
        unzip
        tar
        ca-certificates
        gnupg
        tree
        bash-completion
    )

    case "$PKG_MANAGER" in
        apt)
            local apt_specific=(
                build-essential
                software-properties-common
                apt-transport-https
                python3
                python3-pip
                geany
                firefox
                vlc
                libreoffice
                file
                lsb-release
            )
            install_packages "${common[@]}" "${apt_specific[@]}"
            ;;
        dnf)
            local dnf_specific=(
                @development-tools
                python3
                python3-pip
                geany
                firefox
                vlc
                libreoffice
                file
            )
            install_packages "${common[@]}" "${dnf_specific[@]}"
            ;;
        zypper)
            local zypper_specific=(
                -t pattern devel_basis
                python3
                python3-pip
                geany
                MozillaFirefox
                vlc
                libreoffice
            )
            install_packages "${common[@]}" "${zypper_specific[@]}"
            ;;
        pacman)
            local pacman_specific=(
                base-devel
                python
                python-pip
                geany
                firefox
                vlc
                libreoffice-fresh
            )
            install_packages "${common[@]}" "${pacman_specific[@]}"
            ;;
    esac
}

install_google_chrome() {
    log "Installing Google Chrome..."

    if command -v google-chrome >/dev/null 2>&1 || command -v google-chrome-stable >/dev/null 2>&1; then
        warn "Google Chrome is already installed. Skipping."
        return
    fi

    case "$PKG_MANAGER" in
        apt)
            if [ "$ARCH" != "amd64" ]; then
                warn "Google Chrome is only available for amd64 on Debian-based systems. Skipping."
                return
            fi
            local chrome_deb="/tmp/google-chrome-stable_current_amd64.deb"
            wget -q -O "$chrome_deb" "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb" || error "Failed to download Chrome."
            apt-get install -y "$chrome_deb" || warn "Chrome installation had issues. Check dependencies."
            rm -f "$chrome_deb"
            ;;
        dnf)
            if [ "$ARCH" != "amd64" ] && [ "$ARCH" != "x86_64" ]; then
                warn "Google Chrome is primarily available for x86_64. Skipping."
                return
            fi
            local chrome_rpm="/tmp/google-chrome-stable_current_x86_64.rpm"
            wget -q -O "$chrome_rpm" "https://dl.google.com/linux/direct/google-chrome-stable_current_x86_64.rpm" || error "Failed to download Chrome."
            dnf install -y "$chrome_rpm" || warn "Chrome installation had issues."
            rm -f "$chrome_rpm"
            ;;
        zypper)
            warn "Automated Chrome installation for openSUSE is not fully supported. Please install manually or use Flatpak."
            ;;
        pacman)
            warn "Google Chrome is not in official Arch repositories. Consider using Flatpak or AUR (google-chrome)."
            ;;
        *)
            warn "Chrome installation not supported for this package manager."
            ;;
    esac
}

install_geany() {
    # Already included in common tools, but explicit function for clarity
    if ! command -v geany >/dev/null 2>&1; then
        log "Geany not found after common install. Attempting explicit install..."
        install_packages geany
    else
        log "Geany is installed."
    fi
}

print_summary() {
    echo
    log "============================================"
    log "Installation completed successfully!"
    log "============================================"
    info "Installed packages include:"
    info "  - Google Chrome (if supported)"
    info "  - Geany"
    info "  - Git, curl, wget"
    info "  - Development tools"
    info "  - LibreOffice, VLC, Firefox (where available)"
    info "  - Common utilities (htop, vim, nano, etc.)"
    echo
    log "You may need to log out and back in, or reboot, for some changes to take effect."
    log "Enjoy your new Linux setup!"
}

main() {
    echo
    log "Starting Linux Essentials Installer..."
    echo

    check_root
    detect_architecture
    detect_distro
    update_system
    install_common_tools
    install_google_chrome
    install_geany
    print_summary
}

# Run main function
main "$@"
