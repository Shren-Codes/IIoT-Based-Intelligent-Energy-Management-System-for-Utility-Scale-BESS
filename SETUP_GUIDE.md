# BESS EMS — Project Setup Guide
### Ashok Leyland | Battery Energy Storage System — Energy Management System

---

## Prerequisites

Install these tools before starting:

| Tool | Download |
|------|----------|
| **Docker Desktop** (with WSL2 backend) | https://www.docker.com/products/docker-desktop |
| **Git** | https://git-scm.com/downloads |
| **Python 3.10+** *(optional, for local tests)* | https://www.python.org/downloads |

> [!IMPORTANT]
> Docker Desktop must be **running** before executing any commands below.

---

## Step 1 — Open the Project Folder

Open PowerShell and navigate to the project:

```powershell
cd "D:\ashwin\Shrenica\4th Year\Ashok Leyland\Antigravity_Project"
```

---

## Step 2 — First-Time Build (Build All Images)

Run this **once** to build every Docker image:

```powershell
docker compose -f docker-compose.yml build
```

> This takes 5–10 minutes on first run.

---

## Step 3 — Start All Services

```powershell
docker compose -f docker-compose.yml up -d
```

---

## Step 4 — Run Database Migrations

```powershell
docker compose -f docker-compose.yml run --rm db-migrations
```

> Only needed on first run or after schema changes.

---

## Step 5 — Verify All Containers Are Healthy

```powershell
docker compose -f docker-compose.yml ps
```

All services should show `running` or `healthy`.

---

## Step 6 — Open the Dashboard

```
http://localhost
```

| Field | Value |
|-------|-------|
| Email | `admin@bess.local` |
| Password | `Admin@123` |

> [!IMPORTANT]
> Always use `http://localhost` (port 80). Do NOT use `http://localhost:3000` — login will fail.

---

## Day-to-Day Commands

### Start after PC restart
```powershell
cd "D:\ashwin\Shrenica\4th Year\Ashok Leyland\Antigravity_Project"
docker compose -f docker-compose.yml up -d
```

### Stop the system
```powershell
docker compose -f docker-compose.yml stop
```

### View live logs
```powershell
docker compose -f docker-compose.yml logs -f
```

### View logs for one service
```powershell
docker compose -f docker-compose.yml logs -f svc-ems-core
```

---

## After Code Changes — Rebuild

**Backend (Python) changed:**
```powershell
docker compose -f docker-compose.yml build svc-ems-core
docker compose -f docker-compose.yml up -d svc-ems-core
```

**Frontend (React) changed:**
```powershell
docker compose -f docker-compose.yml build frontend-dashboard
docker compose -f docker-compose.yml up -d frontend-dashboard nginx
```

**Both changed:**
```powershell
docker compose -f docker-compose.yml build svc-ems-core frontend-dashboard
docker compose -f docker-compose.yml up -d
```

---

## Run Unit Tests (Local Python required)

```powershell
pip install pytest pytest-asyncio fakeredis pydantic
$env:PYTHONPATH = "$(Get-Location);$(Get-Location)\shared"
python -m pytest cloud/services/svc-ems-core/tests/ -v
```

Expected: **38 passed**

---

## Service URLs

| Service | URL |
|---------|-----|
| SCADA Dashboard | http://localhost |
| EMS Core API Docs | http://localhost/api/ems/docs |
| Grafana Monitoring | http://localhost:3001 (admin/admin) |
| Prometheus Metrics | http://localhost:9090 |

---

## Troubleshooting

**svc-ems-core keeps restarting**
```powershell
docker compose -f docker-compose.yml logs svc-ems-core
```
Run Step 4 (migrations) again.

**Login says "Invalid credentials"**
Make sure URL is `http://localhost`. Password is `Admin@123` (capital A).

**Port 80 in use**
Stop IIS or any local web server, then run `docker compose up -d` again.

**Full reset (DELETES all data)**
```powershell
docker compose -f docker-compose.yml down -v
docker compose -f docker-compose.yml build
docker compose -f docker-compose.yml up -d
docker compose -f docker-compose.yml run --rm db-migrations
```
