#!/usr/bin/env bash

set -euo pipefail

# Colors
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
WHITE='\033[1;37m'
NC='\033[0m'

PROFILE_DIR="/etc/ufw/applications.d"

print_header() {
    clear
    echo -e "${CYAN}"
    echo "========================================"
    echo "      UFW Application Profile Builder"
    echo "========================================"
    echo -e "${NC}"
}

require_root() {
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}This script must be run as root.${NC}"
        echo -e "${YELLOW}Try: sudo $0${NC}"
        exit 1
    fi
}

prompt() {
    local var_name="$1"
    local text="$2"

    while true; do
        echo -ne "${BLUE}${text}${NC} "
        read -r value

        if [[ -n "$value" ]]; then
            printf -v "$var_name" '%s' "$value"
            break
        fi

        echo -e "${RED}Value cannot be empty.${NC}"
    done
}

create_profile() {
    local profile_file="${PROFILE_DIR}/${PROFILE_NAME}"

    cat > "$profile_file" << EOF
[${PROFILE_NAME}]
title=${TITLE}
description=${DESCRIPTION}
ports=${PORTS}
EOF

    echo -e "\n${GREEN}Profile created:${NC} ${profile_file}"
}

show_profile() {
    echo -e "\n${CYAN}Generated profile:${NC}\n"
    cat "${PROFILE_DIR}/${PROFILE_NAME}"
    echo
}

enable_profile() {
    echo -ne "${YELLOW}Allow this profile in UFW now? [y/N]: ${NC}"
    read -r answer

    if [[ "$answer" =~ ^[Yy]$ ]]; then
        ufw app update "${PROFILE_NAME}" >/dev/null 2>&1 || true
        ufw allow "${PROFILE_NAME}"

        echo -e "${GREEN}Profile enabled successfully.${NC}"
    fi
}

main() {
    require_root
    print_header

    prompt PROFILE_NAME "Profile name (example: Plex):"
    prompt TITLE "Title:"
    prompt DESCRIPTION "Description:"
    prompt PORTS "Ports (example: 32400/tcp or 32400/tcp|1900/udp):"

    create_profile
    show_profile
    enable_profile

    echo -e "\n${GREEN}Done.${NC}"
    echo -e "${WHITE}Example usage:${NC}"
    echo "  ufw allow ${PROFILE_NAME}"
    echo "  ufw app info ${PROFILE_NAME}"
}

main "$@"