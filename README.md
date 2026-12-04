# SYSDASH - System Dashboard

**Team Members:** Saif Eddine EL HADDAD, Walid FIKRI, Hamza ZENAGUI  
**Language:** Bash  
**Platform:** Linux / WSL2

## 1. Project Overview

SYSDASH is a command-line system dashboard developed with Bash.
It helps users monitor system resources, analyze logs, audit security
information, monitor network interfaces and generate reports.

## 2. Features

### 1. System Monitoring
- Operating system and kernel information.
- CPU architecture and number of cores.
- System uptime.
- Memory and disk usage.
- Top five processes by CPU usage.

### 2. Log Analysis
- Recent system logs.
- Authentication failures.
- System errors and their counts.

### 3. Security Audit
- Interactive system users.
- Permissions of sensitive system files.
- First 20 SUID files in selected directories.
- Current umask.

### 4. Network Monitoring
- Network interfaces and IP addresses.
- Default gateway.
- Network statistics.

### 5. Generate Report
- Creates a timestamped text report in the reports directory.

### 6. Live System Dashboard
- CPU, RAM and disk usage.
- HEALTHY, WARNING and CRITICAL status.
- Automatic refresh every two seconds.
- CPU and RAM history graphs using the latest 20 measurements.
## 3. Project Structure
The project contains the following elements:
- code/sysdash.sh: main Bash script.
- reports/: generated system reports.
- .gitignore: Git exclusion rules.
- README.md: project documentation.

## 4. Requirements
- Linux or WSL2.
- Bash and standard Linux utilities such as awk, grep, find, free, df, ps, top and ip.
- System log files may vary depending on the Linux distribution.

## 5. Installation and Execution
Clone the repository:
git clone https://github.com/saifoxhdd-coder/sysdash-linux.git

Enter the project directory:
cd sysdash-linux

Make the script executable:
chmod +x code/sysdash.sh

Run the application:
./code/sysdash.sh

## 6. Live Dashboard
The dashboard refreshes every two seconds.
- HEALTHY: usage below 70%.
- WARNING: usage from 70% to below 90%.
- CRITICAL: usage of 90% or higher.
Press Q to return to the main menu.

## 7. Report Generation
Select option 5 to generate a timestamped text report in the reports directory.

## 8. Author
Developed by Saif Eddine as a Linux system administration project.
