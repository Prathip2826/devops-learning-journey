#!/usr/bin/env bash
# =============================================================================
# user_onboard.sh - Bulk create / remove Linux users from a CSV file
# CSV format: username,group   (example in ../sample-logs/users.csv)
# Usage  : sudo ./user_onboard.sh create users.csv
#          sudo ./user_onboard.sh remove users.csv
# Concepts: useradd, groupadd, usermod, chage, IFS, CSV parsing, random passwords
# =============================================================================
set -euo pipefail

ACTION=${1:-}
CSV=${2:-}
CRED_FILE="/root/new_user_credentials.txt"

[[ $EUID -eq 0 ]] || { echo "Run as root (sudo)"; exit 1; }
[[ -f "$CSV" ]]   || { echo "Usage: $0 create|remove <users.csv>"; exit 1; }

create_users() {
  : > "$CRED_FILE"; chmod 600 "$CRED_FILE"
  while IFS=, read -r user group; do
    [[ -z "$user" || "$user" == "username" ]] && continue   # skip header/blank
    getent group "$group" >/dev/null || { groupadd "$group"; echo "Group created: $group"; }
    if id "$user" &>/dev/null; then
      echo "Skip: $user already exists"
      continue
    fi
    pass=$(openssl rand -base64 12)
    useradd -m -s /bin/bash -g "$group" "$user"
    echo "$user:$pass" | chpasswd
    chage -d 0 "$user"          # force password change on first login
    echo "$user,$group,$pass" >> "$CRED_FILE"
    echo "Created: $user (group: $group)"
  done < "$CSV"
  echo "Credentials saved to $CRED_FILE (root only, chmod 600)"
}

remove_users() {
  while IFS=, read -r user _; do
    [[ -z "$user" || "$user" == "username" ]] && continue
    if id "$user" &>/dev/null; then
      userdel -r "$user" 2>/dev/null && echo "Removed: $user"
    else
      echo "Skip: $user not found"
    fi
  done < "$CSV"
}

case "$ACTION" in
  create) create_users ;;
  remove) remove_users ;;
  *) echo "Action must be create or remove"; exit 1 ;;
esac
