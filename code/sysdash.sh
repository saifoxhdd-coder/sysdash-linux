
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
# Draw an automatic-scale line graph
draw_graph()
{
    local title="$1"
    local graph_color="$2"
    local values="$3"
if [[ "$title" == "CPU USAGE HISTORY (%)" ]]; then
    
    
    values=$(awk -v values="$values" 'BEGIN {
        n = split(values, a, " ")
        for (i = 1; i <= n; i++) {
            if (a[i] < 0) a[i] = 0
            if (a[i] > 100) a[i] = 100
            printf "%s%.1f", (i == 1 ? "" : " "), a[i]
        }
    }')
fi
    echo ""
    echo -e "${graph_color}${title}${NC}"

    awk -v values="$values" '
    BEGIN {
        n = split(values, a, " ")

        if (n < 1) exit
        min = a[1]
        max = a[1]

        for (i = 1; i <= n; i++) {
            if (a[i] < min) min = a[i]
            if (a[i] > max) max = a[i]
        }

       if (max - min < 5) {
    min = min - 2.5
    max = max + 2.5
}

if (min < 0) min = 0
if (max <= min) max = min + 5
          

        min = int(min)
        max = int(max + 0.99)
        range = max - min
        width = (n - 1) * 3 + 1

        for (i = 1; i <= n; i++) {
            y[i] = int((a[i] - min) * 10 / range + 0.5)
            x[i] = (i - 1) * 3
            grid[y[i], x[i]] = "P"
        }

        for (i = 1; i < n; i++) {
            for (j = 1; j < 3; j++) {
                row = int(y[i] + (y[i+1] - y[i]) * j / 3 + 0.5)
                col = x[i] + j
                grid[row, col] = "L"
            }
        }

        for (r = 10; r >= 0; r--) {
            printf "%5.1f |", min + r * range / 10
            for (c = 0; c < width; c++) {
                if (grid[r, c] == "P") printf "●"
                else if (grid[r, c] == "L") printf "·"
                else printf " "
            }
            printf "\n"
        }

        printf "       +"
        for (c = 0; c < width; c++) printf "─"
        printf "\n        1"
        printf "%*s%d\n", width - 1, "", n
    }'

    echo -e "${NC}"
}
# Live System Dashboard
system_health()
{
    cpu_history=()
    ram_history=()
    while true
    do
        clear

        cpu_usage=$(LC_ALL=C top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {for(i=1;i<=NF;i++) if ($i=="id") {printf "%.1f", 100-$(i-1); exit}}')
        memory_usage=$(free | awk '/Mem:/ {printf "%.1f", ($2-$7)/$2*100}')
        disk_usage=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')
        cpu_history+=("$cpu_usage")
        ram_history+=("$memory_usage")

        if [ ${#cpu_history[@]} -gt 20 ]; then
            cpu_history=("${cpu_history[@]:1}")
            ram_history=("${ram_history[@]:1}")
        fi
        
    

        echo -e "${CYAN}==============================================${NC}"
        echo -e "${CYAN}             SYSDASH LIVE DASHBOARD           ${NC}"
        echo -e "${CYAN}==============================================${NC}"
        echo ""
        echo -e "${BLUE}Machine: $(hostname)    Date: $(date '+%d/%m/%Y %H:%M:%S')${NC}"
        echo ""
        echo "--------------- SYSTEM RESOURCES -------------"

        for metric in CPU RAM DISK
        do
        
            case "$metric" in
                CPU) value=$cpu_usage ;;
                RAM) value=$memory_usage ;;
                DISK) value=$disk_usage ;;
            esac

            status=$(awk -v v="$value" 'BEGIN {if (v>=90) print "CRITICAL"; else if (v>=70) print "WARNING"; else print "HEALTHY"}')

            echo ""
            printf "%-5s : %5s%%  [" "$metric" "$value"

            bars=$(awk -v v="$value" 'BEGIN {n=int(v/5); if(n>20)n=20; if(n<0)n=0; print n}')
            for ((i=0; i<20; i++))
            do
                if (( i < bars )); then
                    echo -ne "${GREEN}#${NC}"
                else
                    echo -ne "-"
                fi
            done

            echo "]"

            case "$status" in
                HEALTHY) echo -e "        Status: ${GREEN}$status${NC}" ;;
                WARNING) echo -e "        Status: ${YELLOW}$status${NC}" ;;
                CRITICAL) echo -e "        Status: ${RED}$status${NC}" ;;
            esac
        done
        echo ""
        echo ""
        draw_graph "CPU USAGE HISTORY (%)" "$CYAN" "${cpu_history[*]}"
        draw_graph "RAM USAGE HISTORY (%)" "$GREEN" "${ram_history[*]}"
        echo -e "${CYAN}==============================================${NC}"
        echo -e "${YELLOW}Refreshing every 2 seconds | Press Q to return${NC}"
        echo -e "${CYAN}==============================================${NC}"

        read -t 2 -n 1 key
        if [[ "$key" == "q" || "$key" == "Q" ]]; then
            break
        fi
    done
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
    echo -e "${YELLOW}6. Live System Dashboard${NC}"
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
        6)
            system_health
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
