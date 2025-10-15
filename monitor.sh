# Linux System Monitoring & Automation Tool
#!/bin/bash
#----------------------Phase 1:  Core System Monitoring
set -euo pipefail

# Directories & Log Setup
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="$SCRIPT_DIR/logs"
LOG_FILE="$LOG_DIR/health.log"
Ts="$(date '+%F %T')"

# Create logs directory if not exists
mkdir -p "$LOG_DIR"

# Header
echo "-------- System Health Report --------" >> "$LOG_FILE"
echo "Date: $Ts" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# CPU Usage
echo "CPU Usage:" >> "$LOG_FILE"
top -bn1 | grep "Cpu(s)" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Memory Usage
echo "Memory Usage:" >> "$LOG_FILE"
free -h >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Disk Usage
echo "Disk Usage:" >> "$LOG_FILE"
df -h >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Uptime
echo "System Uptime:" >> "$LOG_FILE"
uptime >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Phase 2: Top Processes by CPU
echo "-------- Top 5 Processes by CPU Usage --------" >> "$LOG_FILE"
ps aux --sort=-%cpu | head -n 6 >> "$LOG_FILE"
echo "---------------------------------------------" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Footer
echo "---------------------------------------------" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

#--------------------------------------Phase 3: Alert Automation
# ----------------------------
ALERT_LOG="$LOG_DIR/alert.log"

# CPU usage check
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')  # user% + system%
if (( ${CPU_USAGE%.*} > 80 )); then
    echo "$(date): High CPU Usage detected: $CPU_USAGE%" >> "$ALERT_LOG"
fi

# Memory usage check
MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f"), $3/$2 * 100}')
if (( MEM_USAGE > 80 )); then
    echo "$(date): High Memory Usage detected: $MEM_USAGE%" >> "$ALERT_LOG"
fi

# Disk usage check
DISK_USAGE=$(df / | awk 'END{print $5}' | sed 's/%//')
if (( DISK_USAGE > 80 )); then
    echo "$(date): High Disk Usage detected: $DISK_USAGE%" >> "$ALERT_LOG"
fi

#--------------------------------------Phase 4: Automation
# ---------------------------
# Phase 4: Daily Summary Report
# ---------------------------

REPORT_FILE="$LOG_DIR/daily_report.log"
TODAY=$(date +%Y-%m-%d)

# Generate summary once per day (at midnight)
if [ "$(date +%H:%M)" == "00:00" ]; then
    if [ -f "$LOG_DIR/health.log" ]; then
        avg_cpu=$(awk '{ total += $4; count++ } END { if (count>0) print total/count; else print 0 }' "$LOG_DIR/health.log")
        avg_mem=$(awk '{ total += $6; count++ } END { if (count>0) print total/count; else print 0 }' "$LOG_DIR/health.log")
        avg_disk=$(awk '{ total += $8; count++ } END { if (count>0) print total/count; else print 0 }' "$LOG_DIR/health.log")

        echo "[$TODAY] Avg CPU: ${avg_cpu}% | Avg Memory: ${avg_mem}% | Avg Disk: ${avg_disk}%" >> "$REPORT_FILE"

        # Optional: Clear health.log after summarizing
        : > "$LOG_DIR/health.log"
    fi
fi


#-----------------------------------Phase 5: Alerts & Notifications
# ---------------------------
# ---------------------------
# Phase 5: Real-Time Notification (CPU, Memory, Disk)
# ---------------------------

ALERT_LOG="$LOG_DIR/alert.log"

CPU_ALERT_LIMIT=80
MEM_ALERT_LIMIT=80
DISK_ALERT_LIMIT=80

# Get current usage values
cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
mem_usage=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
disk_usage=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')

# Check CPU usage
if (( ${cpu_usage%.*} > CPU_ALERT_LIMIT )); then
    echo "⚠️ High CPU usage detected: ${cpu_usage}% at $(date)" >> "$ALERT_LOG"
    notify-send "System Alert" "High CPU usage: ${cpu_usage}%"
fi

# Check Memory usage
if (( ${mem_usage%.*} > MEM_ALERT_LIMIT )); then
    echo "⚠️ High Memory usage detected: ${mem_usage}% at $(date)" >> "$ALERT_LOG"
    notify-send "System Alert" "High Memory usage: ${mem_usage}%"
fi

# Check Disk usage
if (( disk_usage > DISK_ALERT_LIMIT )); then
    echo "⚠️ High Disk usage detected: ${disk_usage}% at $(date)" >> "$ALERT_LOG"
    notify-send "System Alert" "High Disk usage: ${disk_usage}%"
fi
echo "$(date '+%Y-%m-%d %H:%M:%S') CPU $(top -bn1 | grep 'Cpu(s)' | awk '{print $2 + $4}')% Memory $(free | awk '/Mem/{printf("%.2f"), $3/$2*100}')% Disk $(df / | awk 'END{print $5}')"


#--------------------------------------Phase 6: 

# -------------------------------------
