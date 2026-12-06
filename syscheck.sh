#!/usr/bin/env bash

export LC_ALL=C

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "${SCRIPT_DIR}/config/default.conf"
source "${SCRIPT_DIR}/lib/colors.sh"
source "${SCRIPT_DIR}/lib/sysinfo.sh"
source "${SCRIPT_DIR}/lib/checks.sh"

OUTPUT_MODE="text"
CUSTOM_SERVICES=""

print_help() {
    echo "Usage: ./syscheck.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -s, --services <list>   Comma-separated list of systemd services (e.g. ssh,nginx)"
    echo "  -j, --json              Output results in JSON format"
    echo "  -h, --help              Show this help message"
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -s|--services)
                CUSTOM_SERVICES="$2"
                shift 2
                ;;
            -j|--json)
                OUTPUT_MODE="json"
                shift
                ;;
            -h|--help)
                print_help
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                print_help
                exit 1
                ;;
        esac
    done
}

print_header() {
    echo -e "${CYAN}================================${NC}"
    echo -e "${BOLD}          SYSCHECK${NC}"
    echo -e "       SYSTEM DIAGNOSTICS"
    echo -e "${CYAN}================================${NC}"
}

main() {
    parse_args "$@"

    local services_list=()
    if [[ -n "$CUSTOM_SERVICES" ]]; then
        IFS=',' read -ra services_list <<< "$CUSTOM_SERVICES"
    else
        read -ra services_list <<< "$DEFAULT_SERVICES"
    fi

    if [[ "$OUTPUT_MODE" != "json" ]]; then
        print_header
        print_sysinfo
        echo -e "${BOLD}DIAGNOSTICS${NC}"
    fi

    check_cpu
    check_ram
    check_disk
    check_network
    check_dns
    check_services "${services_list[@]}"

    print_summary

    if [[ "$FAILED_CHECKS" -gt 0 ]]; then
        exit 2
    elif [[ "$WARNING_CHECKS" -gt 0 ]]; then
        exit 1
    else
        exit 0
    fi
}

main "$@"
