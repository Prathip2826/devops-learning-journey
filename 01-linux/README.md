\# 🐧 Linux for DevOps



\## What I learned

\- File \& directory management

\- Log analysis with grep, awk, sed

\- Permissions (chmod, chown) \& user management

\- Process, disk \& memory monitoring

\- Services with systemctl, networking tools

\- Bash scripting \& cron automation



\## Key Commands

| Task | Command |

|------|---------|

| Live log watch | `tail -f app.log` |

| Count errors | `grep -c ERROR app.log` |

| Open ports | `ss -tulnp` |

| Disk usage | `df -h`, `du -sh \*` |

| Kill process | `kill -9 <PID>` |

| Service restart | `sudo systemctl restart nginx` |

| Compress | `tar -czvf a.tar.gz folder/` |

| Schedule job | `crontab -e` |



\## Mini Project

`scripts/health.sh`: server health check script (disk, memory, log errors, service status), automated with cron.



\## Practice Environment

Ubuntu on WSL (Windows)

