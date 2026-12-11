<div align="center">

# DevOps Learning Journey

**Hands-on DevOps & Cloud Engineering: one tool at a time, every module backed by working code, real numbers and screenshots.**

![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?logo=git&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?logo=amazonwebservices&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-844FBA?logo=terraform&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)

</div>

---

## About

I'm learning DevOps and Cloud Engineering by building, not just reading. Each module in this repository contains:

- **Working code**: scripts, Dockerfiles, configs that run as documented
- **Measured results**: image sizes, build times, before/after comparisons
- **Proof**: screenshots of real output from my own machine
- **Issues I hit**: what broke, why, and how I fixed it

---

## Progress

| # | Module | What I built | Status |
|---|--------|--------------|--------|
| 01 | [Linux & Bash](01-linux/README.md) | 5 automation scripts: health report, log analyzer, backup rotation, self-healing service watchdog, bulk user onboarding | ✅ Done |
| 02 | [Git & GitHub](02-git-github/README.md) | 10-scenario practice lab, secret-scanning pre-commit hook, Conventional Commits hook, branch protection | ✅ Done |
| 03 | [Docker](03-docker/README.md) | Multi-stage builds, layer caching, volumes, networks + a [three-tier app](https://github.com/Prathip2826/three-tier-app-docker) on Docker Compose | ✅ Done |
| 04 | CI/CD | GitHub Actions pipeline: build, test, scan, push to Docker Hub | ⏳ In progress |
| 05 | AWS | EC2, S3, IAM, VPC, ELB, RDS | 🔜 |
| 06 | Terraform | Infrastructure as Code on AWS | 🔜 |
| 07 | Kubernetes | Deployments, Services, Helm, ArgoCD | 🔜 |
| 08 | Monitoring | Prometheus, Grafana | 🔜 |

---

## Key Results

| Module | Result |
|--------|--------|
| Docker | Backend image **1.68 GB → 206 MB** with a multi-stage build on `python:3.12-slim` |
| Docker | Dependency install step **14.3 s → 0 s** on rebuild by reordering Dockerfile layers |
| Docker | Three-tier stack starts healthy from a fresh `git clone` with two commands |
| Linux | Log analyzer flags 5xx error rate above 5% and IPs with the most failed requests |
| Linux | Watchdog detects a stopped Nginx, restarts it and verifies HTTP 200 |
| Git | Pre-commit hook blocks AWS keys, tokens, private keys and `.env` files |

---

## Projects

### [three-tier-app-docker](https://github.com/Prathip2826/three-tier-app-docker)
Nginx → Flask (Gunicorn) → PostgreSQL, orchestrated with Docker Compose.

- Multi-stage, non-root backend image published on [Docker Hub](https://hub.docker.com/r/prathip2826/three-tier-backend)
- Health checks on every service; startup waits for dependencies to be healthy
- Internal network isolates the database; only Nginx exposes a port
- Persistent data in a named volume

*The same project will be extended in the next modules: CI/CD pipeline → AWS deployment → Terraform → Kubernetes.*

---

## Skills Covered So Far

| Area | Tools & concepts |
|------|------------------|
| Operating system | Linux (Ubuntu), systemd, permissions, users, processes, networking tools |
| Scripting | Bash (`set -euo pipefail`, `getopts`, `trap`, functions), cron |
| Version control | Git branching, merge vs rebase, reflog recovery, hooks, pull requests, branch protection |
| Containers | Dockerfile, multi-stage builds, layer caching, volumes, networks, Docker Compose, Docker Hub |
| Web / data | Nginx reverse proxy, Gunicorn, PostgreSQL |

---

## Lab Setup

| | |
|---|---|
| Host | Windows 11 |
| Linux | Ubuntu on WSL 2 (systemd enabled) |
| Container runtime | Docker Engine 29 + Compose |
| Editor | VS Code, nano |

---

## Repository Structure

```
devops-learning-journey/
├── 01-linux/          # Command reference, 5 Bash scripts, sample logs, troubleshooting scenarios
├── 02-git-github/     # Practice lab script, pre-commit & commit-msg hooks, aliases
├── 03-docker/         # Labs: caching, multi-stage, volumes, networks; interview notes
└── ...                # One folder per module
```

Each module folder has its own `README.md` with commands, explanations and a `screenshots/` folder.

---

## How I Work

- Every change goes through a **branch and pull request**; `main` is protected
- Commit messages follow **Conventional Commits** (`feat:`, `fix:`, `docs:`)
- Secrets never enter the repo; a pre-commit hook enforces it
- Numbers in the READMEs are measured on my machine, not copied

---

## Connect

- LinkedIn: [Prathip](https://www.linkedin.com/in/prathip-raja-a9a179330/)
- GitHub: [@Prathip2826](https://github.com/Prathip2826)
- Docker Hub: [prathip2826](https://hub.docker.com/u/prathip2826)
