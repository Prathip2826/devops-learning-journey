#!/usr/bin/env bash
# =============================================================================
# system_health.sh - Server health report with thresholds and colour output
# Usage  : ./system_health.sh [-d DISK_LIMIT] [-m MEM_LIMIT] [-o report.txt]
# Example: ./system_health.sh -d 70 -m 75 -o reports/health_$(date +%F).txt
# Concepts: getopts, functions, colours, awk, exit codes, tee
# =============================================================================
set -euo pipefail

DISK_LIMIT=80
MEM_LIMIT=80
OUTPUT=""
SERVICES=("nginx" "cron" "ssh")
STATUS=0   # 0 = healthy, 1 = warning found

GREEN="\e[32m"; YELLOW="\e[33m"; RED="\e[31m"; BLUE="\e[34m"; RESET="\e[0m"

usage() {
  echo "Usage: $0 [-d disk_limit%] [-m mem_limit%] [-o output_file]"
  exit 1
}

while getopts ":d:m:o:h" opt; do
  case $opt in
    d) DISK_LIMIT=$OPTARG ;;
    m) MEM_LIMIT=$OPTARG ;;
    o) OUTPUT=$OPTARG ;;
    h|*) usage ;;
  esac
done

ok()   { echo -e "${GREEN}[OK]${RESET}   $*"; }
warn() { echo -e "${YELLOW}[WARN]${RESET} $*"; STATUS=1; }
fail() { echo -e "${RED}[FAIL]${RESET} $*"; STATUS=1; }
header() { echo -e "\n${BLUE}==== $* ====${RESET}"; }

check_system() {
  header "System Info"
  echo "Hostname : $(hostname)"
  echo "OS       : $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
  echo "Kernel   : $(uname -r)"
  echo "Uptime   : $(uptime -p)"
  echo "Load avg : $(cut -d' ' -f1-3 /proc/loadavg)"
  echo "CPU cores: $(nproc)"
}

check_disk() {
  header "Disk Usage (limit ${DISK_LIMIT}%)"
  # Skip pseudo filesystems, read mount point + usage %
  df -h --output=target,pcent -x tmpfs -x devtmpfs -x overlay 2>/dev/null | tail -n +2 |
  while read -r mount used; do
    pct=${used%\%}
    if (( pct >= DISK_LIMIT )); then
      warn "$mount is at ${pct}%"
    else
      ok "$mount is at ${pct}%"
    fi
  done
}

check_memory() {
  header "Memory (limit ${MEM_LIMIT}%)"
  read -r total used <<< "$(free -m | awk '/Mem:/ {print $2, $3}')"
  pct=$(( used * 100 / total ))
  if (( pct >= MEM_LIMIT )); then
    warn "Memory ${used}MB / ${total}MB (${pct}%)"
  else
    ok "Memory ${used}MB / ${total}MB (${pct}%)"
  fi
}

check_top_processes() {
  header "Top 5 processes by CPU"
  ps -eo pid,user,%cpu,%mem,comm --sort=-%cpu | head -n 6
}

check_services() {
  header "Services"
  for svc in "${SERVICES[@]}"; do
    if pgrep -x "$svc" >/dev/null || pgrep -x "${svc}d" >/dev/null; then
      ok "$svc is running"
    else
      fail "$svc is NOT running"
    fi
  done
}

check_ports() {
  header "Listening ports"
  if command -v ss >/dev/null; then
    ss -tuln | awk 'NR>1 {print $1, $5}' | sort -u | head -n 10
  else
    echo "ss not installed (sudo apt install iproute2)"
  fi
}

main() {
  echo -e "${BLUE}Health report generated at $(date '+%F %T')${RESET}"
  check_system
  check_disk
  check_memory
  check_top_processes
  check_services
  check_ports
  header "Result"
  if (( STATUS == 0 )); then ok "Server is healthy"; else warn "Issues found, check above"; fi
  return $STATUS
}

if [[ -n "$OUTPUT" ]]; then
  mkdir -p "$(dirname "$OUTPUT")"
  # Show on screen AND save without colour codes
  main | tee >(sed 's/\x1b\[[0-9;]*m//g' > "$OUTPUT") || STATUS=$?
  sleep 0.2
  echo "Report saved to $OUTPUT"
else
  main || STATUS=$?
fi
exit $STATUS
