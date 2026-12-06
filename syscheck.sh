#!/usr/bin/env bash

export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/lib/colors.sh"
source "${SCRIPT_DIR}/lib/sysinfo.sh"

print_header() {
    echo -e "${CYAN}================================${NC}"
    echo -e "${BOLD}          SYSCHECK${NC}"
    echo -e "       SYSTEM DIAGNOSTICS"
    echo -e "${CYAN}================================${NC}"
}

main() {
    print_header
    print_sysinfo
}

main "$@"