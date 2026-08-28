# ⚡ IIoT-Based Intelligent Energy Management System (EMS) for Utility-Scale BESS

An Industrial IoT (IIoT) and SCADA-enabled Energy Management System designed for Utility-Scale Battery Energy Storage Systems (BESS). The platform integrates real-time telemetry processing, deterministic dispatch optimization, safety-critical constraints, and a Human-In-The-Loop (HITL) approval workflow within a modular, containerized architecture.

---

## 📌 Project Overview

Utility-scale battery storage requires a balance between **economic optimization** (e.g., peak shaving, renewable integration, low-cost charging) and **stringent battery safety** (thermal limits, state-of-charge protection, grid disconnects).

This project implements an end-to-end EMS that:
1. **Monitors live field telemetry** (voltage, current, power, cell temperatures, SOC, SOH, grid state).
2. **Executes deterministic decision strategies** prioritizing safety above all economic modes.
3. **Implements Human-In-The-Loop (HITL)** governance — economic mode changes require operator confirmation while safety shutdowns and grid-backup events execute automatically.
4. **Visualizes live operations on an interactive SCADA dashboard** with real-time WebSocket feeds and power-flow tracking.

---

## ✨ Key Features

- **🛡️ Safety-First Rule Engine & Constraint Validator**
  - Instant hardware-level safety shutdown on over-temperature (>60°C), low SOC (<10%), or degraded SOH (<70%).
  - Automatic islanding on grid outage without requiring manual confirmation.
  - Active power constraints and PCS (Power Conversion System) setpoint boundaries validation prior to dispatch.

- **🤝 Human-In-The-Loop (HITL) Mode Transition Governance**
  - Economic optimization proposals (e.g., Solar Surplus Charging, Peak Shaving, Night-Time Low-Cost Charging) generate pending recommendations.
  - Interactive SCADA operator approval queue with timeout-based expiration and pre-execution telemetry re-validation.

- **☀️ Dynamic Optimization Strategies**
  - **Solar Surplus Integration:** Automatically routes excess PV generation to battery charging or grid export based on capacity limits.
  - **Peak Shaving:** Mitigates peak demand exceedances using reserve-aware battery discharge.
  - **Night-Time Charging:** Exploits off-peak tariff windows for cost-effective grid charging.
  - **Predictive Solar Pre-charging:** Incorporates weather outlook forecasts to prepare storage for cloudy days.

- **📊 Modern Web SCADA Console**
  - Real-time animated power flow diagrams (Solar, Battery, Grid, Load).
  - Alarm acknowledgment and event timeline tracking.
  - Built-in Scenario Simulator to validate deterministic EMS behaviors across edge cases.

- **📈 Observability & Diagnostics**
  - Native Prometheus metric instrumentation across EMS decision latency, state transitions, and constraint validation counts.
  - TimescaleDB hypertable persistence for high-throughput time-series analytics.

---

## 🏗️ Architecture & Clean Design

The system follows **Clean Architecture & Domain-Driven Design (DDD)** principles to separate business rules from infrastructure:


---

## 🛠️ Tech Stack

| Layer | Technologies |
|---|---|
| **Backend & Core EMS** | Python 3.12, FastAPI, Pydantic v2, SQLAlchemy, AsyncIO |
| **Frontend SCADA** | React 18, TypeScript, Material UI (MUI), Zustand, Vite |
| **Real-Time Data & Messaging** | WebSockets, Redis (Pub/Sub & Caching), Mosquitto (MQTT) |
| **Databases** | TimescaleDB (PostgreSQL time-series engine), Alembic |
| **Observability** | Prometheus, Grafana |
| **Infrastructure & Gateway** | Docker, Docker Compose, Nginx (Reverse Proxy & Gateway) |
| **Testing** | pytest, pytest-asyncio, fakeredis |

---

## 🚀 Quick Start (Local Deployment)

### Prerequisites
- [Docker Desktop](https://www.docker.com/products/docker-desktop) (running with WSL2 on Windows)
- [Git](https://git-scm.com/)

### 1. Clone & Navigate
```bash
# ==============================================================================
# 🚀 BESS EMS — Build & Run Commands
# ==============================================================================

# 1. Clone & Navigate
git clone https://github.com/Shren-Codes/IIoT-Based-Intelligent-Energy-Management-System-for-Utility-Scale-BESS.git
cd IIoT-Based-Intelligent-Energy-Management-System-for-Utility-Scale-BESS

# 2. Build container images
docker compose -f docker-compose.yml build

# 3. Start all microservices in the background
docker compose -f docker-compose.yml up -d

# 4. Run database migrations
docker compose -f docker-compose.yml run --rm db-migrations

# ==============================================================================
# 🌐 Access Platform
# ==============================================================================
# SCADA Web Dashboard  : http://localhost
# Default Credentials  : admin@bess.local / Admin@123
# EMS Core API Docs    : http://localhost/api/ems/docs
# Grafana Monitoring   : http://localhost:3001 (admin / admin)
# Prometheus Metrics   : http://localhost:9090
