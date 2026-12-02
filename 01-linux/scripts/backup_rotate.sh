#!/usr/bin/env bash
# =============================================================================
# backup_rotate.sh - Compressed, timestamped backups that keep only the latest N
# Usage  : ./backup_rotate.sh <source_dir> <backup_dir> [keep_count]
# Example: ./backup_rotate.sh ~/devops ~/backups 5
# Cron   : 0 2 * * * /path/backup_rotate.sh /var/www /backups 7 >> /var/log/backup.log 2>&1
# Concepts: tar, timestamps, find, ls -t, logging, trap, checksums
# =============================================================================
set -euo pipefail

SRC=${1:-}
DEST=${2:-}
KEEP=${3:-5}

log() { echo "[$(date '+%F %T')] $*"; }

if [[ -z "$SRC" || -z "$DEST" ]]; then
  echo "Usage: $0 <source_dir> <backup_dir> [keep_count]" >&2
  exit 1
fi
[[ -d "$SRC" ]] || { log "ERROR: source $SRC not found"; exit 1; }

mkdir -p "$DEST"
STAMP=$(date +%Y%m%d_%H%M%S)
NAME="$(basename "$SRC")_${STAMP}.tar.gz"
ARCHIVE="$DEST/$NAME"

# If the script fails midway, delete the half-written archive
trap 'log "Backup failed, cleaning up"; rm -f "$ARCHIVE"' ERR

log "Backing up $SRC -> $ARCHIVE"
tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"

# Verify the archive can be read, then store a checksum
tar -tzf "$ARCHIVE" >/dev/null
sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"
SIZE=$(du -h "$ARCHIVE" | cut -f1)
log "Backup OK ($SIZE), checksum saved"

# Rotation: keep newest $KEEP archives, delete the rest
COUNT=$(ls -1 "$DEST"/*.tar.gz 2>/dev/null | wc -l)
if (( COUNT > KEEP )); then
  ls -1t "$DEST"/*.tar.gz | tail -n +"$((KEEP + 1))" | while read -r old; do
    rm -f "$old" "$old.sha256"
    log "Deleted old backup: $(basename "$old")"
  done
fi
log "Backups kept: $(ls -1 "$DEST"/*.tar.gz | wc -l) (limit $KEEP)"
