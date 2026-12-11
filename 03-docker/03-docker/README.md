# Docker

Learning notes and hands-on labs for Docker, practised on Ubuntu (WSL 2) with Docker Engine 29.

**Project built in this module:** [three-tier-app-docker](https://github.com/<your-username>/three-tier-app-docker): Nginx + Flask + PostgreSQL with Docker Compose.

---

## Core Concepts

| Term | Meaning |
|------|---------|
| Image | Read-only template built in layers (app + dependencies + OS files) |
| Container | A running instance of an image, isolated with its own filesystem, network and processes |
| Registry | Stores images (Docker Hub, Amazon ECR) |
| Dockerfile | Instructions to build an image |
| Volume | Storage managed by Docker that outlives containers |
| Network | Lets containers reach each other by service name |

**Container vs VM:** a VM virtualises hardware and runs a full guest OS (GBs, boots in minutes). A container shares the host kernel and isolates only the process (MBs, starts in seconds).

**What happens on `docker run`:** client → Docker daemon → image pulled from the registry if missing → container created and started.

---

## Commands I Use Most

```bash
# Containers
docker run -d -p 8080:80 --name web nginx    # detached, port mapping
docker ps -a                                 # running + stopped
docker logs -f web                           # follow logs
docker exec -it web sh                       # shell inside container
docker stop web && docker rm web
docker stats                                 # live CPU / memory

# Images
docker build -t app:v1 .
docker build -f Dockerfile.slim -t app:v2 .
docker images
docker history app:v2                        # layers and their sizes
docker rmi app:v1

# Data & networking
docker volume ls / inspect / rm
docker network create mynet
docker network connect mynet db

# Debugging
docker inspect web                           # full config, IP, mounts
docker inspect --format '{{.State.Health.Status}}' web

# Compose
docker compose up -d --build
docker compose ps
docker compose logs -f backend
docker compose exec backend sh
docker compose down -v

# Clean up
docker system df                             # disk usage
docker image prune                           # dangling images
```

---

## Lab 1: Dockerfile and Layer Caching

**Problem:** with `COPY . .` before `RUN pip install`, any code change invalidated the dependency layer and pip reinstalled everything (**14.3 s** per build).

**Fix:** copy `requirements.txt` and install first, then copy the code.

```dockerfile
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
```

**Result:** the dependency layer is `CACHED`; pip step went from **14.3 s → 0 s**.

![Layer caching](screenshots/02-layer-caching.png)

---

## Lab 2: Multi-Stage Build and Non-Root User

```dockerfile
FROM python:3.12-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim
WORKDIR /app
COPY --from=builder /install /usr/local
COPY . .
RUN useradd -m appuser
USER appuser
CMD ["python", "app.py"]
```

| Image | Base | Disk usage | Content size |
|-------|------|-----------|--------------|
| `flask-app:v1` | `python:3.12`, single stage | 1.64 GB | 424 MB |
| `flask-app:v2` | `python:3.12-slim`, multi-stage | 185 MB | 44.9 MB |

**~89% smaller.** `docker run --rm flask-app:v2 whoami` → `appuser`.

![Image size](screenshots/01-image-size.png)
![Non-root](screenshots/03-non-root.png)

---

## Lab 3: Volumes

Created a table in Postgres, **deleted the container**, started a new one with the same volume. The data was still there.

```bash
docker run -d --name db -e POSTGRES_PASSWORD=pass -v pgdata:/var/lib/postgresql/data postgres:16-alpine
docker exec -it db psql -U postgres -c "CREATE TABLE test(name text); INSERT INTO test VALUES ('prathip');"
docker rm -f db
docker run -d --name db -e POSTGRES_PASSWORD=pass -v pgdata:/var/lib/postgresql/data postgres:16-alpine
docker exec -it db psql -U postgres -c "SELECT * FROM test;"   # row still exists
```

![Volume persistence](screenshots/04-volume-persistence.png)

---

## Lab 4: Networks

On a user-defined network, containers resolve each other **by name** through Docker's built-in DNS.

```bash
docker network create mynet
docker network connect mynet db
docker run --rm --network mynet postgres:16-alpine \
  sh -c "PGPASSWORD=pass psql -h db -U postgres -c 'SELECT * FROM test;'"
```

---

## Issues I Hit

| Issue | Cause | Fix |
|-------|-------|-----|
| `curl: Connection reset by peer` right after `docker run` | App had not finished starting | Wait / use health checks instead of assuming readiness |
| `JSONArgsRecommended` build warning | `CMD python app.py` (shell form) | `CMD ["python", "app.py"]` so the app gets `SIGTERM` directly |
| First build took ~9 minutes | Pulling the ~1 GB `python:3.12` base image | Use `-slim` base images |
| `docker` needed `sudo` | User not in `docker` group | `sudo usermod -aG docker $USER`, then reopen the shell |

---

## Interview Notes

- **CMD vs ENTRYPOINT:** `CMD` is the default command and is easy to override; `ENTRYPOINT` fixes the executable and `CMD` supplies default arguments
- **COPY vs ADD:** prefer `COPY`; `ADD` also fetches URLs and auto-extracts tar files
- **Volume vs bind mount:** volumes are managed by Docker (databases); bind mounts map a host path (local development, config files)
- **Why multi-stage:** build tools stay out of the final image → smaller, faster to pull, smaller attack surface
- **Why non-root:** limits damage if the container is compromised
- **Shell vs exec form:** exec form makes the app PID 1 so it receives stop signals
- **`depends_on` alone is not enough:** it waits for the container to start, not to be ready; use `condition: service_healthy`
