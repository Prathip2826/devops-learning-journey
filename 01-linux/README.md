<div align="center">

# 🐧 Linux for DevOps

**Hands-on Linux administration, log analysis and Bash automation, practised on Ubuntu (WSL)**

![Ubuntu](https://img.shields.io/badge/Ubuntu-24.04-E95420?logo=ubuntu&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-Scripting-4EAA25?logo=gnubash&logoColor=white)
![WSL](https://img.shields.io/badge/WSL-2-0078D6?logo=windows&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success)

</div>

---

## 📑 Table of Contents
1. [Why Linux for DevOps](#-why-linux-for-devops)
2. [Lab Environment](#-lab-environment)
3. [Folder Structure](#-folder-structure)
4. [Command Reference](#-command-reference)
5. [Automation Scripts](#-automation-scripts)
6. [Real-World Troubleshooting Scenarios](#-real-world-troubleshooting-scenarios)
7. [Screenshots](#-screenshots)
8. [Key Learnings](#-key-learnings)

---

## 💡 Why Linux for DevOps
Most cloud servers, Docker containers and Kubernetes nodes run Linux. A DevOps engineer uses Linux every day to:
- Debug servers through **logs**, **processes** and **network tools**
- Automate repetitive work with **Bash scripts** and **cron**
- Manage **users, permissions and services** securely

---

## 🖥️ Lab Environment
| Item | Details |
|------|---------|
| Host OS | Windows 11 |
| Linux | Ubuntu on WSL 2 |
| Init system | systemd (enabled via `/etc/wsl.conf`) |
| Editor | nano, VS Code |

```bash
# Setup used
wsl --install                     # PowerShell (admin)
sudo apt update && sudo apt upgrade -y
sudo apt install -y nginx htop net-tools dnsutils tree zip unzip
```

---

## 📁 Folder Structure
```
01-linux/
├── README.md
├── scripts/
│   ├── system_health.sh      # Server health report with thresholds
│   ├── log_analyzer.sh       # Nginx access log analysis (top IPs, errors, traffic)
│   ├── backup_rotate.sh      # Timestamped backups with rotation + checksum
│   ├── service_watchdog.sh   # Self-healing: auto-restart failed services
│   └── user_onboard.sh       # Bulk user creation from CSV
├── sample-logs/
│   ├── access.log            # 300-line Nginx-style access log
│   ├── app.log               # Application log with INFO/WARN/ERROR
│   └── users.csv             # Input for user_onboard.sh
└── screenshots/
```

---

## 📘 Command Reference

### 1. Files & Directories
| Command | What it does |
|---------|--------------|
| `pwd` | Show current directory |
| `ls -lah` | List all files with permissions and human-readable sizes |
| `mkdir -p a/b/c` | Create nested directories |
| `cp -r src/ dest/` | Copy a directory recursively |
| `mv old new` | Move or rename |
| `rm -rf dir/` | Force delete a directory (be careful) |
| `tree -L 2` | Show folder structure 2 levels deep |
| `ln -s /path/target link` | Create a symbolic link |

### 2. Viewing & Searching
| Command | What it does |
|---------|--------------|
| `cat`, `less`, `head -n 20`, `tail -n 20` | Read files |
| `tail -f /var/log/nginx/access.log` | Follow a log live |
| `find / -name "*.log" -size +100M` | Find large log files |
| `find . -mtime -1 -type f` | Files changed in the last day |
| `grep -rin "error" /var/log/` | Recursive, case-insensitive search with line numbers |
| `grep -E "ERROR|WARN" app.log` | Match multiple patterns |
| `grep -v INFO app.log` | Exclude matching lines |

### 3. Text Processing (log analysis power tools)
```bash
# Count log levels
awk '{print $3}' sample-logs/app.log | sort | uniq -c | sort -rn

# Top 5 IPs hitting the server
awk '{print $1}' sample-logs/access.log | sort | uniq -c | sort -rn | head -5

# All 5xx errors with time and URL
awk '$9 >= 500 {print $4, $7, $9}' sample-logs/access.log

# Errors grouped by component, e.g. [db], [auth]
grep ERROR sample-logs/app.log | awk '{print $4}' | sort | uniq -c

# Replace text in place (with a backup copy)
sed -i.bak 's/ERROR/CRITICAL/g' app.log

# Extract the date column
cut -d' ' -f1 sample-logs/app.log | sort -u
```

### 4. Permissions & Ownership
| Command | What it does |
|---------|--------------|
| `chmod 755 script.sh` | rwx for owner, r-x for group and others |
| `chmod 600 key.pem` | Owner read/write only (required for SSH keys) |
| `chmod +x script.sh` | Make executable |
| `chown user:group file` | Change owner and group |
| `umask` | Default permission mask |

> **r = 4, w = 2, x = 1** → `7 = rwx`, `6 = rw-`, `5 = r-x`, `4 = r--`

### 5. Users & Groups
| Command | What it does |
|---------|--------------|
| `whoami`, `id` | Current user and groups |
| `sudo useradd -m -s /bin/bash dev1` | Create user with home folder and bash shell |
| `sudo passwd dev1` | Set password |
| `sudo usermod -aG docker dev1` | Add user to a group |
| `sudo chage -l dev1` | Password expiry info |
| `sudo userdel -r dev1` | Delete user and home folder |
| `getent passwd`, `getent group` | List users and groups |

### 6. Processes
| Command | What it does |
|---------|--------------|
| `ps aux --sort=-%mem \| head` | Top memory-consuming processes |
| `top`, `htop` | Live process monitor |
| `pgrep nginx`, `pidof nginx` | Find PID |
| `kill -15 PID` / `kill -9 PID` | Graceful / force stop |
| `nohup ./app.sh &` | Run in background, survives logout |
| `jobs`, `fg`, `bg` | Manage background jobs |
| `lsof -i :80` | Which process is using port 80 |

### 7. System Resources
| Command | What it does |
|---------|--------------|
| `df -h` | Disk usage per filesystem |
| `du -sh * \| sort -h` | Folder sizes, sorted |
| `free -h` | RAM and swap |
| `uptime`, `cat /proc/loadavg` | Load average |
| `nproc`, `lscpu` | CPU info |
| `vmstat 2 5` | CPU, memory, IO stats every 2s |

### 8. Services (systemd)
```bash
sudo systemctl start|stop|restart|reload nginx
sudo systemctl enable nginx          # start on boot
systemctl status nginx               # status + recent logs
systemctl list-units --type=service --state=running
journalctl -u nginx -f               # follow service logs
journalctl -u nginx --since "1 hour ago"
```

### 9. Networking
| Command | What it does |
|---------|--------------|
| `ip a`, `ip r` | IP addresses and routes |
| `ping -c 4 host` | Reachability |
| `curl -I https://site` | HTTP headers / status code |
| `curl -s -o /dev/null -w "%{http_code}" url` | Status code only (used in health checks) |
| `ss -tulnp` | Listening ports and the process behind them |
| `dig +short google.com`, `nslookup` | DNS lookup |
| `nc -zv host 443` | Test if a port is open |
| `traceroute host` | Network path |
| `cat /etc/hosts`, `cat /etc/resolv.conf` | Local DNS config |

### 10. Archives, Transfer & Packages
```bash
tar -czvf backup.tar.gz folder/      # create
tar -tzvf backup.tar.gz              # list contents
tar -xzvf backup.tar.gz -C /target   # extract
scp -i key.pem file ubuntu@IP:/tmp/  # copy to server
rsync -avz src/ user@IP:/dest/       # sync only changes
sudo apt update && sudo apt install -y pkg
apt list --installed | grep nginx
```

### 11. Cron Scheduling
```
* * * * *  command
│ │ │ │ └─ day of week (0-6, Sun=0)
│ │ │ └─── month (1-12)
│ │ └───── day of month (1-31)
│ └─────── hour (0-23)
└───────── minute (0-59)
```
| Schedule | Meaning |
|----------|---------|
| `*/5 * * * *` | Every 5 minutes |
| `0 2 * * *` | Daily at 2 AM |
| `0 9 * * 1-5` | Weekdays at 9 AM |
| `0 0 1 * *` | First day of every month |

---

## ⚙️ Automation Scripts

All scripts use `set -euo pipefail`, input validation, functions and logging.

```bash
cd scripts && chmod +x *.sh
```

### 1️⃣ `system_health.sh`: Server Health Report
Checks OS info, disk and memory against thresholds, top CPU processes, service status and open ports. Colour-coded output, optional report file, exit code `1` when issues are found (so it can be used in CI or monitoring).
```bash
./system_health.sh                          # default limits 80%
./system_health.sh -d 70 -m 75              # custom limits
./system_health.sh -o reports/health_$(date +%F).txt
```
**Concepts:** `getopts`, functions, arrays, `awk`, `tee`, exit codes

### 2️⃣ `log_analyzer.sh`: Access Log Analysis
Analyses an Nginx-format access log: total requests, top IPs, status code breakdown with %, top URLs, traffic per hour, 5xx error rate with alert, and IPs generating the most failed requests (possible attackers).
```bash
./log_analyzer.sh ../sample-logs/access.log 5
```
**Concepts:** `awk` field processing, `sort | uniq -c`, `printf` formatting

### 3️⃣ `backup_rotate.sh`: Backup with Rotation
Creates timestamped `.tar.gz` backups, verifies them, stores a SHA-256 checksum, and deletes old backups beyond the keep limit. Cleans up partial archives if something fails.
```bash
./backup_rotate.sh ~/devops ~/backups 5
# cron: 0 2 * * * /home/prath/scripts/backup_rotate.sh /var/www /backups 7 >> /var/log/backup.log 2>&1
```
**Concepts:** `tar`, `trap`, `sha256sum`, `ls -t` rotation

### 4️⃣ `service_watchdog.sh`: Self-Healing Service Monitor
Checks that a service is active **and** that its URL returns HTTP 2xx/3xx. If not, restarts it up to 3 times and dumps the last journal logs if recovery fails.
```bash
sudo ./service_watchdog.sh nginx http://localhost
sudo systemctl stop nginx && sudo ./service_watchdog.sh nginx http://localhost   # test recovery
```
**Concepts:** `systemctl is-active`, `curl` health checks, retry loops, root check

### 5️⃣ `user_onboard.sh`: Bulk User Onboarding
Reads `username,group` from a CSV, creates missing groups and users with random passwords, forces a password change on first login, and stores credentials in a root-only file.
```bash
sudo ./user_onboard.sh create ../sample-logs/users.csv
getent group developers
sudo ./user_onboard.sh remove ../sample-logs/users.csv
```
**Concepts:** CSV parsing with `IFS`, `useradd`, `chpasswd`, `chage`, `openssl rand`

---

## 🔧 Real-World Troubleshooting Scenarios

<details>
<summary><b>🔴 Scenario 1: "Disk is full"</b></summary>

```bash
df -h                                   # which filesystem is full?
sudo du -sh /var/* | sort -h            # which folder is big?
sudo find /var/log -size +100M          # large logs
sudo journalctl --vacuum-size=200M      # shrink journal
sudo truncate -s 0 /var/log/big.log     # empty a log safely (don't rm open files)
```
</details>

<details>
<summary><b>🔴 Scenario 2: "Website is not loading"</b></summary>

```bash
systemctl status nginx                  # is the service running?
sudo ss -tulnp | grep :80               # is it listening on port 80?
curl -I http://localhost                # does it respond locally?
sudo nginx -t                           # config syntax error?
sudo tail -n 50 /var/log/nginx/error.log
# Works locally but not from outside → check firewall / cloud security group
```
</details>

<details>
<summary><b>🔴 Scenario 3: "Server is slow"</b></summary>

```bash
uptime                                  # load average vs nproc
top                                     # which process is eating CPU?
free -h                                 # is RAM / swap exhausted?
ps aux --sort=-%mem | head -5
vmstat 2 5                              # high 'wa' = disk IO bottleneck
```
</details>

<details>
<summary><b>🔴 Scenario 4: "Permission denied"</b></summary>

```bash
ls -l file                              # check owner and mode
id                                      # am I in the right group?
sudo chown appuser:appuser file
chmod 640 file
# For SSH keys: chmod 400 key.pem
```
</details>

<details>
<summary><b>🔴 Scenario 5: "Port already in use"</b></summary>

```bash
sudo lsof -i :8080                      # who is using it?
sudo ss -tulnp | grep 8080
sudo kill -15 <PID>
```
</details>

---

## 📸 Screenshots

| # | What it shows |
|---|---------------|
| 1 | WSL Ubuntu setup |
| 2 | System health report |
| 3 | Log analyzer output |
| 4 | Backup rotation |
| 5 | Watchdog recovering nginx |
| 6 | Bulk user creation |
| 7 | Cron job running |
| 8 | Networking commands |

### 1. WSL Ubuntu Setup
![WSL setup](screenshots/01-wsl-setup.png)

### 2. System Health Report
![Health report](screenshots/02-system-health.png)

### 3. Log Analyzer
![Log analyzer](screenshots/03-log-analyzer.png)

### 4. Backup with Rotation
![Backup rotation](screenshots/04-backup-rotate.png)

### 5. Self-Healing Watchdog
![Watchdog](screenshots/05-watchdog.png)

### 6. Bulk User Onboarding
![User onboarding](screenshots/06-user-onboard.png)

### 7. Cron Automation
![Cron](screenshots/07-cron.png)

### 8. Networking
![Networking](screenshots/08-networking.png)

---

## 🎯 Key Learnings
- Logs are the first place to look: `grep`, `awk`, `sort | uniq -c` answer most questions quickly
- Always check **service → port → local curl → firewall** when an app is unreachable
- Scripts should validate input, log with timestamps and return meaningful exit codes
- `set -euo pipefail` and `trap` make Bash scripts safer
- Least privilege: correct ownership and `chmod 600/640` instead of `777`

---

<div align="center">

⬅️ [Back to Journey](../README.md) | Next: [Git & GitHub](../02-git-github/README.md) ➡️

</div>
