#!/bin/bash
# Server health check script

echo "===== Health Report: $(date) ====="
echo "User: $(whoami)"

# Disk check
DISK=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
if [ "$DISK" -gt 80 ]; then
  echo "WARNING: Disk usage ${DISK}%"
else
  echo "Disk OK: ${DISK}%"
fi

# Memory
echo "Memory:"; free -h | grep Mem

# Count errors in log (argument-a file name kudukkalaam)
LOG=${1:-lab1/app.log}
echo "Errors in $LOG: $(grep -c ERROR "$LOG")"

# Loop example
for svc in nginx cron; do
  if pgrep -x "$svc" > /dev/null; then
    echo "$svc is RUNNING"
  else
    echo "$svc is STOPPED"
  fi
done
