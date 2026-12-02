#!/usr/bin/env bash
# =============================================================================
# service_watchdog.sh - Auto-restart a service if it goes down (self-healing)
# Usage  : sudo ./service_watchdog.sh <service> [check_url]
# Example: sudo ./service_watchdog.sh nginx http://localhost
# Cron   : */5 * * * * /path/service_watchdog.sh nginx http://localhost >> /var/log/watchdog.log 2>&1
# Concepts: systemctl, curl health checks, retries, root check, logging
# =============================================================================
set -uo pipefail

SERVICE=${1:-}
URL=${2:-}
MAX_RETRIES=3

log() { echo "[$(date '+%F %T')] [$SERVICE] $*"; }

[[ -n "$SERVICE" ]] || { echo "Usage: $0 <service> [check_url]"; exit 1; }
[[ $EUID -eq 0 ]]   || { echo "Run as root: sudo $0 $*"; exit 1; }

is_healthy() {
  systemctl is-active --quiet "$SERVICE" || return 1
  if [[ -n "$URL" ]]; then
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")
    [[ "$code" =~ ^(2|3) ]] || { log "HTTP check failed (status $code)"; return 1; }
  fi
  return 0
}

if is_healthy; then
  log "Healthy"
  exit 0
fi

log "DOWN! Trying to restart..."
for ((i = 1; i <= MAX_RETRIES; i++)); do
  systemctl restart "$SERVICE"
  sleep 3
  if is_healthy; then
    log "Recovered after attempt $i"
    exit 0
  fi
  log "Attempt $i failed"
done

log "CRITICAL: could not recover after $MAX_RETRIES attempts"
journalctl -u "$SERVICE" -n 10 --no-pager
exit 2
