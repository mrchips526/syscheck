#!/usr/bin/env bash

print_sysinfo() {
    local sys_hostname
    sys_hostname=$(hostname)

    local sys_os="Unknown Linux"
    if [[ -f /etc/os-release ]]; then
        sys_os=$(grep -E '^PRETTY_NAME=' /etc/os-release | cut -d '"' -f 2)
    fi

    local sys_kernel
    sys_kernel=$(uname -r)
    local sys_arch
    sys_arch=$(uname -m)

    local sys_uptime
    sys_uptime=$(uptime -p | sed 's/^up //')

    echo -e "${BOLD}SYSTEM INFORMATION${NC}"
    echo "Hostname : ${sys_hostname}"
    echo "OS       : ${sys_os}"
    echo "Kernel   : ${sys_kernel} (${sys_arch})"
    echo "Uptime   : ${sys_uptime}"
    echo ""
}