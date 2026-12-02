#!/usr/bin/env bash
# =============================================================================
# log_analyzer.sh - Analyse an Nginx/Apache access log like an SRE
# Usage  : ./log_analyzer.sh <access.log> [top_n]
# Example: ./log_analyzer.sh ../sample-logs/access.log 5
# Concepts: awk, sort, uniq, arrays in awk, printf formatting, input validation
# =============================================================================
set -euo pipefail

LOG=${1:-}
TOP=${2:-5}

if [[ -z "$LOG" || ! -f "$LOG" ]]; then
  echo "Error: give a valid log file. Usage: $0 <access.log> [top_n]" >&2
  exit 1
fi

line() { printf '%*s\n' 60 '' | tr ' ' '-'; }

TOTAL=$(wc -l < "$LOG")
echo "Log file      : $LOG"
echo "Total requests: $TOTAL"
line

echo "Top $TOP IP addresses"
awk '{print $1}' "$LOG" | sort | uniq -c | sort -rn | head -n "$TOP" |
  awk '{printf "  %-18s %s requests\n", $2, $1}'
line

echo "HTTP status code summary"
awk '{print $9}' "$LOG" | sort | uniq -c | sort -rn |
  awk -v t="$TOTAL" '{printf "  %s  %4d  (%.1f%%)\n", $2, $1, $1*100/t}'
line

echo "Top $TOP requested URLs"
awk '{print $7}' "$LOG" | sort | uniq -c | sort -rn | head -n "$TOP" |
  awk '{printf "  %-30s %s hits\n", $2, $1}'
line

echo "Requests per hour"
awk -F'[:[]' '{print $3":00"}' "$LOG" | sort | uniq -c |
  awk '{printf "  %s  %s\n", $2, $1}'
line

ERRORS=$(awk '$9 >= 500' "$LOG" | wc -l)
NOTFOUND=$(awk '$9 == 404' "$LOG" | wc -l)
echo "5xx server errors : $ERRORS"
echo "404 not found     : $NOTFOUND"

echo "IPs with most 4xx/5xx (possible attackers or broken clients)"
awk '$9 >= 400 {print $1}' "$LOG" | sort | uniq -c | sort -rn | head -n 3 |
  awk '{printf "  %-18s %s failed requests\n", $2, $1}'
line

ERROR_RATE=$(awk -v e="$ERRORS" -v t="$TOTAL" 'BEGIN {printf "%.1f", e*100/t}')
echo "5xx error rate: ${ERROR_RATE}%"
if awk -v r="$ERROR_RATE" 'BEGIN {exit !(r > 5)}'; then
  echo "ALERT: error rate above 5%, investigate the backend!"
fi
