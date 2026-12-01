
#!/bin/bash
# SYSDASH COLORS
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'	
# ==========================================
# SYSDASH - System Dashboard
# Author: Saif Eddine
# ==========================================
# System Monitoring function
system_monitoring()
{
    echo "========== SYSTEM MONITORING =========="

    echo ""
    echo "--- SYSTEM INFORMATION ---"
    echo "Operating System: $(. /etc/os-release && echo "$PRETTY_NAME")"
    echo "Kernel Version: $(uname -r)"
    echo "Architecture: $(uname -m)"
    echo "CPU Cores: $(nproc)"
    echo "--- SYSTEM UPTIME ---"
    uptime

    echo ""
    echo "--- MEMORY USAGE ---"
    free -h

    echo ""
    echo "--- DISK USAGE ---"
    df -h /

    echo ""
    echo "--- TOP 5 PROCESSES ---"
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
}

# Log Analysis function
log_analysis()
{
    echo "========== LOG ANALYSIS =========="

    echo ""
    echo "--- RECENT SYSTEM LOGS ---"
    tail -n 10 /var/log/syslog

    echo ""
    echo "--- AUTHENTICATION FAILURES ---"
    grep -Ei "authentication failure|Failed password|Invalid user" /var/log/auth.log | tail -n 10

    echo ""
    echo "--- SYSTEM ERRORS ---"
    grep -i "error" /var/log/syslog | tail -n 10
    echo ""
    echo "--- LOG ANALYSIS SUMMARY ---"

    auth_count=$(grep -Eic "authentication failure|Failed password|Invalid user" /var/log/auth.log || true)

    error_count=$(grep -ic "error" /var/log/syslog || true)

    echo "Authentication failures: $auth_count"
    echo "System error messages: $error_count"
}

# Security Audit function
security_audit()
{
    echo "========== SECURITY AUDIT =========="

    echo ""
    echo "--- SYSTEM USERS ---"
    getent passwd | awk -F: '$7 !~ /(nologin|false)$/ {print $1}'

    echo ""
    echo "--- SENSITIVE FILE PERMISSIONS ---"
    ls -l /etc/passwd /etc/shadow

    echo ""
    echo "--- SUID FILES (FIRST 20) ---"
    find /usr/bin /usr/local/bin -perm -4000 -type f 2>/dev/null | head -n 20

    echo ""
    echo "--- CURRENT UMASK ---"
    umask
}
	# Main menu
# Network Monitoring
network_monitoring()
{
    echo ""
    echo "========== NETWORK MONITORING =========="
    echo ""

    echo "--- NETWORK INTERFACES ---"
    ip -brief address 2>/dev/null || echo "Network information unavailable."

    echo ""
    echo "--- DEFAULT GATEWAY ---"
    ip route | awk '$1 == "default" {print; found=1} END {if (!found) print "No default gateway found."}'

    echo ""
    echo "--- NETWORK STATISTICS ---"
    ip -s link
}
# Generate Report
generate_report()
{
    mkdir -p reports

    report_file="reports/sysdash_report_$(date '+%Y%m%d_%H%M%S').txt"

    {
        echo "======================================"
        echo "          SYSDASH SYSTEM REPORT"
        echo "======================================"
        echo "Date: $(date)"
        echo "Machine: $(hostname)"
        echo "User: $(whoami)"

        echo ""
        echo "--- SYSTEM INFORMATION ---"
        uname -a

        echo ""
        echo "--- SYSTEM UPTIME ---"
        uptime

        echo ""
        echo "--- MEMORY USAGE ---"
        free -h

        echo ""
        echo "--- DISK USAGE ---"
        df -h /

        echo ""
        echo "--- NETWORK INTERFACES ---"
        ip -brief address

        echo ""
        echo "--- CURRENT UMASK ---"
        umask

        echo ""
        echo "========== END OF REPORT =========="
    } > "$report_file"

    echo "Report generated successfully!"
    echo "Saved at: $report_file"
}
while true
do
    clear  

    echo "======================================"
    echo -e "${CYAN}          SYSDASH DASHBOARD${NC}"    
    echo "======================================"
    echo -e "${BLUE}Machine: $(hostname)${NC}"
    echo -e "${BLUE}User: $(whoami)${NC}"
    echo -e "${BLUE}Date: $(date '+%d/%m/%Y')${NC}"
    echo -e "${BLUE}Time: $(date '+%H:%M:%S')${NC}"

    echo "======================================"
    echo -e "${YELLOW}1. System Monitoring${NC}"
    echo -e "${YELLOW}2. Log Analysis${NC}"
    echo -e "${YELLOW}3. Security Audit${NC}"
    echo -e "${YELLOW}4. Network Monitoring${NC}"
    echo -e "${YELLOW}5. Generate Report${NC}"
    echo -e "${RED}0. Exit${NC}"
    echo "======================================"

    read -p "Choose an option: " choice

    case "$choice" in
        1)
            system_monitoring
            ;;
        2)
            log_analysis
            ;;
        3)
            security_audit
            ;;
        4)
            network_monitoring
            ;;
        5)
            generate_report
            ;;
        0)
            echo "Exiting SYSDASH..."
            exit 0
            ;;
        *)
            echo "Invalid option!"
            ;;
    esac

    read -p "Press Enter to continue..."
done
