#!/usr/bin/env bash

TOTAL_CHECKS=0
PASSED_CHECKS=0
WARNING_CHECKS=0
FAILED_CHECKS=0

log_result() {
    local status="$1"
    local component="$2"
    local details="$3"

    ((TOTAL_CHECKS++))

    case "$status" in
        OK)
            ((PASSED_CHECKS++))
            echo -e "[${GREEN}OK${NC}] ${component} (${details})"
            ;;
        WARNING)
            ((WARNING_CHECKS++))
            echo -e "[${YELLOW}WARNING${NC}] ${component} (${details})"
            ;;
        FAILED)
            ((FAILED_CHECKS++))
            echo -e "[${RED}FAILED${NC}] ${component} (${details})"
            ;;
    esac
}

check_cpu() {
    local cores
    cores=$(nproc)
    
    local load_1m
    load_1m=$(awk '{print $1}' /proc/loadavg)

    local usage_pct
    usage_pct=$(awk -v load="$load_1m" -v cores="$cores" 'BEGIN { printf "%.0f", (load / cores) * 100 }')

    local status="OK"
    if [[ "$usage_pct" -ge 90 ]]; then
        status="FAILED"
    elif [[ "$usage_pct" -ge 70 ]]; then
        status="WARNING"
    fi

    log_result "$status" "CPU" "Load: ${load_1m}, Cores: ${cores}, ~${usage_pct}%"
}

check_ram() {
    local mem_total mem_avail
    mem_total=$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)
    mem_avail=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)

    local usage_pct
    usage_pct=$(awk -v total="$mem_total" -v avail="$mem_avail" 'BEGIN { printf "%.0f", ((total - avail) / total) * 100 }')

    local status="OK"
    if [[ "$usage_pct" -ge 90 ]]; then
        status="FAILED"
    elif [[ "$usage_pct" -ge 75 ]]; then
        status="WARNING"
    fi

    log_result "$status" "RAM" "${usage_pct}% used"
}

check_disk() {
    local usage_pct
    usage_pct=$(df -P / | awk 'NR==2 {print $5}' | tr -d '%')

    local status="OK"
    if [[ "$usage_pct" -ge 90 ]]; then
        status="FAILED"
    elif [[ "$usage_pct" -ge 80 ]]; then
        status="WARNING"
    fi

    log_result "$status" "DISK" "/ is ${usage_pct}% full"
}

check_network() {
    if ping -c 1 -W 2 8.8.8.8 > /dev/null 2>&1; then
        log_result "OK" "NETWORK" "Internet reachable (8.8.8.8)"
    else
        log_result "FAILED" "NETWORK" "No internet connection"
    fi
}

check_dns() {
    if ping -c 1 -W 2 google.com > /dev/null 2>&1; then
        log_result "OK" "DNS" "Domain resolution working"
    else
        log_result "FAILED" "DNS" "Unable to resolve google.com"
    fi
}

check_services() {
    local services=("$@")

    for service in "${services[@]}"; do
        if ! systemctl list-unit-files "${service}.service" > /dev/null 2>&1 && ! systemctl status "$service" > /dev/null 2>&1; then
            log_result "WARNING" "SERVICE: ${service}" "not installed"
            continue
        fi

        if systemctl is-active --quiet "$service"; then
            log_result "OK" "SERVICE: ${service}" "active"
        else
            log_result "FAILED" "SERVICE: ${service}" "inactive / failed"
        fi
    done
}

print_summary() {
    local sys_status="${GREEN}OK${NC}"
    if [[ "$FAILED_CHECKS" -gt 0 ]]; then
        sys_status="${RED}FAILED${NC}"
    elif [[ "$WARNING_CHECKS" -gt 0 ]]; then
        sys_status="${YELLOW}WARNING${NC}"
    fi

    echo "--------------------------------"
    echo -e "${BOLD}SUMMARY${NC}"
    echo "Total checks  : ${TOTAL_CHECKS}"
    echo "Passed        : ${PASSED_CHECKS}"
    echo "Warnings      : ${WARNING_CHECKS}"
    echo "Failed        : ${FAILED_CHECKS}"
    echo -e "System status : ${sys_status}"
    echo "--------------------------------"
}