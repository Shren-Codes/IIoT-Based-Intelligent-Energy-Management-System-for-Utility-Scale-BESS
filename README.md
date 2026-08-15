# Intelligent BESS EMS Platform

### IIoT-Based Intelligent Energy Management System for Utility-Scale Battery Energy Storage Systems

> An enterprise-oriented, cloud-native Battery Energy Storage System (BESS) Energy Management Platform engineered for real-time telemetry processing, deterministic energy dispatch, battery safety enforcement, Digital Twin visualization, predictive maintenance foundations, and SCADA-style operator supervision.

---

## Overview

The **Intelligent BESS EMS Platform** is a modular Energy Management System designed to demonstrate the software architecture and control intelligence required for **utility-scale Battery Energy Storage Systems (BESS)**.

The platform integrates:

* Real-time BESS telemetry
* Deterministic Energy Management System (EMS) decision-making
* Battery and equipment safety constraint validation
* Charge/discharge dispatch planning
* Operator override and supervisory control
* Digital Twin visualization
* Predictive maintenance foundations
* Event-driven communication
* MQTT-based IIoT telemetry
* WebSocket real-time streaming
* Time-series data management
* RBAC-secured operator access
* Prometheus/Grafana observability
* Containerized microservice deployment

The system follows enterprise software engineering principles including:

**Clean Architecture, Domain-Driven Design (DDD), SOLID, CQRS, Repository Pattern, Dependency Injection, Event-Driven Architecture, and Microservice Architecture.**

---

# System Architecture

```text
                         ┌──────────────────────────┐
                         │      BESS / Grid Site    │
                         │                          │
                         │  BMS │ PCS │ PLC │ EMS   │
                         └────────────┬─────────────┘
                                      │
                               MQTT / Telemetry
                                      │
                                      ▼
                    ┌─────────────────────────────────┐
                    │       Telemetry Ingestion       │
                    │                                 │
                    │ MQTT │ Validation │ Normalizing │
                    └────────────────┬────────────────┘
                                     │
                                     ▼
                    ┌─────────────────────────────────┐
                    │          svc-telemetry           │
                    │     Real-Time Telemetry API     │
                    └────────────────┬────────────────┘
                                     │
                          Redis / Event Infrastructure
                                     │
                                     ▼
              ┌──────────────────────────────────────────────┐
              │                  EMS CORE                    │
              │                                              │
              │  Telemetry → State → Rules → Constraints     │
              │       → Dispatch → Command → Explanation     │
              └──────────────────────┬───────────────────────┘
                                     │
                   ┌─────────────────┼─────────────────┐
                   │                 │                 │
                   ▼                 ▼                 ▼
            Decision Store       Event Bus        Digital Twin
                   │                 │                 │
                   ▼                 ▼                 ▼
              TimescaleDB       WebSocket        Virtual BESS
                                     │
                                     ▼
                         ┌─────────────────────────┐
                         │   SCADA-Style Console   │
                         │                         │
                         │ EMS │ Alarms │ Power    │
                         │ Flow │ Weather │ Twin   │
                         └─────────────────────────┘

                    Observability Layer
              Prometheus │ Grafana │ Nginx
```

---

# Engineering Architecture

The platform is structured around **Clean Architecture and Domain-Driven Design**, separating business rules from infrastructure concerns.

```text
┌───────────────────────────────────────────────┐
│                 Presentation                  │
│       REST APIs │ WebSockets │ Controllers    │
├───────────────────────────────────────────────┤
│                  Application                  │
│ Commands │ Queries │ Services │ CQRS Handlers │
├───────────────────────────────────────────────┤
│                    Domain                     │
│ Entities │ Aggregates │ Value Objects │ Rules │
├───────────────────────────────────────────────┤
│                Infrastructure                 │
│ PostgreSQL │ Redis │ MQTT │ SQLAlchemy │ APIs │
└───────────────────────────────────────────────┘
```

### Architectural Principles

* Clean Architecture
* Domain-Driven Design
* SOLID Principles
* Separation of Concerns
* Dependency Inversion
* Repository Pattern
* Dependency Injection
* CQRS
* Event-Driven Architecture
* Microservice Architecture
* Shared Kernel
* Domain Events
* API Gateway Pattern
* Hardware Abstraction
* Configuration-Driven Deployment

---

# EMS Decision Pipeline

The EMS Core is the operational intelligence layer of the platform.

```text
Telemetry Input
      │
      ▼
State Manager
      │
      ▼
Rule Engine
      │
      ▼
Safety Constraint Validator
      │
      ▼
Dispatch Planner
      │
      ▼
Command Executor
      │
      ▼
Explanation Service
      │
      ▼
Event Bus
      │
      ├──────────────► Digital Twin
      │
      ├──────────────► Decision Persistence
      │
      └──────────────► WebSocket
                              │
                              ▼
                         Operator Console
```

The architecture is designed to separate:

**measurement → state estimation → decision logic → safety validation → dispatch → execution → observability**

---

# EMS Operational State Machine

The EMS incorporates a deterministic operational state machine containing:

```text
NORMAL
PEAK_SHAVING
LOAD_SHIFTING
RENEWABLE_INTEGRATION
GRID_CHARGING
BATTERY_DISCHARGING
ISLAND_MODE
GRID_RESTORING
EMERGENCY
FAULT
```

State transitions include:

* Transition validation
* Hysteresis
* Transition timestamps
* Previous-state tracking
* Transition reasons
* Safety-driven state changes

This prevents uncontrolled state oscillation and provides traceability for operator decisions.

---

# Rule-Based EMS Engine

The decision engine uses a **priority-ordered deterministic rule hierarchy**.

| Priority | Category              |
| -------: | --------------------- |
|        0 | Emergency Grid Events |
|        1 | Battery Safety        |
|        2 | Equipment Protection  |
|        3 | Operator Overrides    |
|        4 | Optimization          |
|        5 | Idle                  |

Safety and emergency conditions take precedence over optimization objectives.

### Example operating logic

```text
SOC < 20%
    → Grid Charging

SOC > 95%
    → Stop Charging

Temperature > 45°C
    → Thermal Derating

Temperature > 55°C
    → Emergency Shutdown

Grid Failure
    → Island Mode

Solar Generation > Load
    → Renewable Integration

High Grid Price
    → Peak Shaving

Low Grid Price
    → Load Shifting
```

This deterministic control approach provides predictable and explainable EMS behavior.

---

# Battery & Power System Intelligence

The platform models and monitors:

### Battery

* State of Charge (SOC)
* State of Health (SOH)
* Voltage
* Current
* Temperature
* Charge/discharge limits
* Battery operating constraints

### Power System

* Grid import
* Grid export
* Solar generation
* Load demand
* Battery power
* Power flow direction
* Grid connectivity
* PCS operating limits

### Energy Management Use Cases

* Peak Shaving
* Load Shifting
* Renewable Energy Integration
* Grid Charging
* Battery Discharge
* Island Mode
* Grid Restoration
* Backup Power operation foundations

---

# Safety Constraint Validation

Every dispatch decision is intended to pass through a dedicated **constraint validation layer** before command execution.

```text
EMS Decision
     │
     ▼
Dispatch Target
     │
     ▼
Constraint Validator
     │
     ├── VALID
     │     ↓
     │  Command Executor
     │
     └── REJECTED
           ↓
      Constraint Violation
```

Constraint categories include:

* SOC operating boundaries
* SOH limitations
* Temperature limits
* Voltage limits
* Current limits
* PCS power limits
* Charge/discharge limits
* Grid import/export constraints
* Emergency conditions
* Operator override validity

The design ensures that **optimization does not override safety constraints**.

---

# Digital Twin

The platform includes a **Digital Twin service** representing the operational state of the physical BESS.

The Digital Twin tracks:

* SOC
* SOH
* Voltage
* Temperature
* Battery power
* Grid power
* Solar power
* Load power
* Grid connectivity
* Inverter state
* EMS operating state

Conceptual flow:

```text
Physical BESS
      │
      ▼
Telemetry
      │
      ▼
Digital Twin
      │
      ├── Live State
      ├── Power Flow
      ├── Operational Context
      └── Scenario Foundation
```

The architecture provides a foundation for future **what-if simulation, anomaly correlation, predictive analysis, and operational scenario evaluation**.

---

# Predictive Maintenance

The platform contains a predictive maintenance foundation for battery health monitoring.

Current capabilities include:

* Anomaly detection framework
* Battery degradation pattern analysis
* SOH trend analysis
* Remaining Useful Life (RUL) estimation foundation
* Maintenance alert generation
* Statistical baseline analysis

The architecture is designed to accommodate future machine-learning models without coupling ML logic directly to the EMS control layer.

---

# Real-Time IIoT Communication

## MQTT

MQTT provides the foundation for edge-to-cloud telemetry communication.

```text
BMS / PCS / Sensors
        │
        ▼
      MQTT
        │
        ▼
Telemetry Ingestion
        │
        ▼
     EMS Core
```

Typical telemetry includes:

* SOC
* SOH
* Voltage
* Current
* Temperature
* Grid status
* Solar generation
* Load demand
* Frequency
* Power flow

---

# WebSocket Streaming

The operator console uses WebSocket-based real-time communication.

Conceptual payload:

```json
{
  "telemetry": {
    "soc": 78.5,
    "battery_voltage": 800.2,
    "temperature": 28.4
  },
  "decision": {
    "type": "PEAK_SHAVING",
    "priority": 4,
    "confidence": 0.95
  },
  "explanation": {
    "reason": "Grid peak hours active",
    "rule": "PEAK_SHAVING_RULE"
  },
  "stateMachine": {
    "current": "PEAK_SHAVING",
    "previous": "NORMAL"
  },
  "digitalTwin": {
    "powerFlow": {
      "solar": 120,
      "grid": -80,
      "battery": 200
    }
  }
}
```

The frontend maintains:

* JWT-authenticated sessions
* WebSocket lifecycle management
* Heartbeat handling
* Automatic reconnection
* Real-time state updates

---

# SCADA-Style Operator Console

The React frontend provides a supervisory monitoring interface inspired by industrial SCADA/HMI workflows.

### EMS Console

Displays:

* Current EMS state
* Active decision
* Decision priority
* Triggered rule
* Decision explanation
* Confidence
* Operating context

### Power Flow

Visualizes:

```text
Solar ───────┐
             │
Grid ────────┼──► BESS / PCS ───► Load
             │
Battery ─────┘
```

### Digital Twin

Provides a live virtual representation of BESS operating conditions.

### Decision Timeline

Provides historical decision visibility.

### Operator Control Center

Provides controlled manual intervention through the EMS override framework.

### Weather Context

Displays environmental context including:

* Solar irradiance
* Cloud cover
* Wind speed
* Temperature
* Weather forecast

---

# Microservice Architecture

The platform currently defines **12 backend services**.

| Service                      | Responsibility                      |
| ---------------------------- | ----------------------------------- |
| `svc-auth`                   | JWT/OAuth2 authentication           |
| `svc-identity`               | Users, organizations and RBAC       |
| `svc-asset-management`       | Sites and BESS asset hierarchy      |
| `svc-telemetry`              | Telemetry API and real-time data    |
| `svc-digital-twin`           | BESS virtual representation         |
| `svc-ems-core`               | EMS decision and dispatch logic     |
| `svc-predictive-maintenance` | Battery health analytics            |
| `svc-alarm-engine`           | Alarm lifecycle architecture        |
| `svc-bms`                    | BMS abstraction                     |
| `svc-optimization`           | Economic dispatch foundation        |
| `svc-telemetry-ingestion`    | Protocol-level ingestion foundation |
| `svc-gateway`                | API Gateway / BFF foundation        |

The project currently has **7 services reported as operational**, while the remaining services are scaffolded or under active implementation.

---

# Authentication & Authorization

The platform implements enterprise-oriented authentication and authorization mechanisms including:

* JWT-based authentication
* OAuth2-compatible token flow
* Argon2id password hashing
* Role-Based Access Control (RBAC)
* Access tokens
* Refresh tokens
* Account lockout
* Stateless authorization
* Protected frontend routes
* Authenticated WebSocket connections

### Defined Roles

```text
Administrator
Operator
Engineer
Viewer
```

---

# Data Architecture

## PostgreSQL

Used for transactional and relational data including:

* Users
* Organizations
* Roles
* Sites
* Assets
* Decisions
* Application metadata

## TimescaleDB

Used for high-throughput BESS telemetry and time-series workloads.

Conceptual data flow:

```text
Telemetry
    ↓
Time-Series Storage
    ↓
TimescaleDB
    ↓
EMS Analytics
    ↓
Historical Analysis
```

## Redis

Used for:

* Event-oriented communication
* Pub/Sub
* Session/cache workloads
* Real-time buffering
* WebSocket message support

---

# Observability

The platform incorporates an observability stack using:

* Prometheus
* Grafana
* Nginx Exporter
* Redis Exporter
* PostgreSQL Exporter

### EMS Metrics

Examples include:

```text
ems_decisions_total
ems_active_overrides
ems_dispatch_commands_total
ems_constraint_validation_failures
telemetry_messages_processed_total
telemetry_ingestion_latency_seconds
```

### Authentication Metrics

```text
login_success_total
login_failure_total
token_refresh_total
```

This provides visibility across:

```text
Infrastructure
      +
Application
      +
EMS Business Metrics
```

---

# API Gateway & Reverse Proxy

Nginx provides the gateway/reverse-proxy layer.

Capabilities include:

* Service routing
* API proxying
* WebSocket upgrade support
* Rate limiting
* Security headers
* Dynamic Docker DNS resolution
* Container restart resilience

Configured security controls include:

* HSTS
* X-Frame-Options
* X-Content-Type-Options
* Referrer-Policy
* Permissions-Policy
* API rate limiting

---

# Containerized Deployment

The platform is containerized using Docker Compose.

Current documented deployment includes:

```text
17 containers
```

with:

* Health checks
* Startup dependency ordering
* Multi-stage builds
* Shared environment configuration
* Service isolation
* Nginx reverse proxy
* PostgreSQL
* TimescaleDB
* Redis
* Prometheus
* Grafana

Typical startup:

```bash
docker compose up --build -d
```

---

# Shared Kernel

A reusable Python Shared Kernel provides common platform capabilities across services.

Examples include:

```text
shared/
├── security/
│   ├── jwt.py
│   └── password.py
│
├── database/
│   └── session.py
│
├── domain/
│   └── base.py
│
├── events/
│   ├── in_memory.py
│   └── kafka.py
│
├── observability/
│   ├── metrics.py
│   └── service_metrics.py
│
├── exceptions/
│   └── base.py
│
└── cqrs.py
```

This reduces duplication and establishes common cross-service infrastructure.

---

# Technology Stack

### Backend

`Python` `FastAPI` `SQLAlchemy` `Alembic` `Pydantic` `asyncio` `asyncpg`

### Frontend

`React` `TypeScript` `Vite` `Material UI` `Zustand` `TanStack Query` `Axios`

### Databases

`PostgreSQL` `TimescaleDB` `Redis`

### IIoT / Communication

`MQTT` `WebSocket`

### Infrastructure

`Docker` `Docker Compose` `Nginx`

### Observability

`Prometheus` `Grafana`

### Security

`JWT` `OAuth2` `Argon2id` `RBAC`

### Architecture

`Clean Architecture` `DDD` `SOLID` `CQRS` `Repository Pattern` `Dependency Injection` `Event-Driven Architecture` `Microservices`

### Energy Systems

`BESS` `EMS` `BMS` `PCS` `SOC` `SOH` `Peak Shaving` `Load Shifting` `Renewable Integration` `Grid Support` `Energy Dispatch`

---

# Engineering Metrics

| Metric                   | Current Documented State |
| ------------------------ | -----------------------: |
| Backend services defined |                       12 |
| Operational services     |                        7 |
| Scaffolded services      |                        5 |
| Docker containers        |                       17 |
| React components         |                       21 |
| Backend Python files     |                      66+ |
| API endpoints            |                      30+ |
| Nginx routes             |                       12 |
| Prometheus metrics       |                      15+ |
| Database tables          |                        7 |
| Alembic migrations       |                        2 |

These figures reflect the documented project state and are subject to change as implementation progresses.

---

# Current Implementation Status

## Completed / Operational

* [x] Microservice architecture
* [x] Clean Architecture structure
* [x] Domain-Driven Design foundations
* [x] Shared Kernel
* [x] JWT authentication
* [x] RBAC
* [x] Asset management foundation
* [x] Telemetry service
* [x] Digital Twin service
* [x] EMS Core components
* [x] Rule-based EMS logic
* [x] State machine
* [x] Constraint validation
* [x] Dispatch planning
* [x] Command abstraction
* [x] React operator console
* [x] WebSocket infrastructure
* [x] Redis infrastructure
* [x] PostgreSQL / TimescaleDB
* [x] Docker Compose deployment
* [x] Prometheus instrumentation
* [x] Grafana infrastructure
* [x] Nginx gateway
* [x] MQTT foundation

## Current Milestone

### EMS Core Live Execution Pipeline

The current development milestone is focused on connecting the existing EMS components into a continuously executing runtime:

```text
Live Telemetry
      ↓
EMS Runtime
      ↓
Decision Engine
      ↓
Safety Validation
      ↓
Dispatch
      ↓
Decision Persistence
      ↓
Event Bus
      ↓
WebSocket
      ↓
Live Operator Console
```

The milestone also includes automated scenario validation and safe handling of stale/missing telemetry.

---

# Validation Scenarios

The EMS is being validated against deterministic operating scenarios including:

| Scenario               | Expected Behavior              |
| ---------------------- | ------------------------------ |
| Normal Operation       | Normal EMS state               |
| Peak Demand            | Peak shaving                   |
| Low SOC                | Grid charging                  |
| High Temperature       | Thermal derating               |
| Critical Temperature   | Emergency shutdown             |
| Grid Failure           | Island mode                    |
| Renewable Surplus      | Battery charging               |
| Safety vs Optimization | Safety takes precedence        |
| Constraint Violation   | Dispatch rejected              |
| Operator Override      | Controlled manual intervention |
| Stale Telemetry        | Safe degradation               |

These scenarios provide a foundation for unit, integration, and system-level EMS validation.

---

# Development Roadmap

```text
Architecture & Infrastructure        ✓
Authentication & IAM                 ✓
Asset Management                     ✓
Telemetry Infrastructure             ✓
EMS Core Components                  ✓
Digital Twin Foundation              ✓
Predictive Maintenance Foundation    ✓
        │
        ▼
EMS Live Execution Pipeline          ◐
        │
        ▼
Alarm Engine Integration             ○
        │
        ▼
EMS Decision Persistence              ○
        │
        ▼
Scenario & Integration Validation    ○
        │
        ▼
Economic Dispatch Optimization       ○
        │
        ▼
Predictive Maintenance ML             ○
        │
        ▼
Edge Telemetry Deployment             ○
        │
        ▼
Real BMS / PCS Interfaces             ○
        │
        ▼
Kafka Event Streaming                 ○
        │
        ▼
Kubernetes / Production Deployment    ○
```

`✓` Completed
`◐` In Progress
`○` Planned

---

# Design Philosophy

The project is built around a simple engineering principle:

> **Safety first. Deterministic control before optimization. Observability before scale.**

The EMS therefore separates:

```text
Sensing
   ↓
State Estimation
   ↓
Decision
   ↓
Safety Validation
   ↓
Dispatch
   ↓
Execution
   ↓
Auditability
   ↓
Visualization
```

This separation enables future expansion toward:

* Economic optimization
* Predictive maintenance
* Edge computing
* Hardware-in-the-loop testing
* Real BMS/PCS integration
* Distributed event streaming
* Multi-site BESS management
* Kubernetes-based deployment

without coupling these capabilities directly into the core EMS decision logic.

---

# Security Notice

This repository should not contain:

* Production credentials
* API keys
* Private certificates
* Database passwords
* MQTT credentials
* JWT secrets
* Real industrial telemetry
* Internal company infrastructure details
* Confidential company documentation

Use environment variables and `.env.example` templates for configuration.

**Never commit production secrets to Git.**

---

# Disclaimer

This repository represents an engineering and software architecture implementation for BESS Energy Management System development and simulation.

Hardware control interfaces, protection systems, grid-code compliance, and safety certification require appropriate engineering validation, hardware-in-the-loop testing, commissioning procedures, and qualified engineering review before deployment in a real industrial power system.

---

# Project Focus

**Battery Energy Storage Systems · Energy Management Systems · Industrial IoT · Energy Dispatch · Battery Analytics · Digital Twin · Real-Time Control · Power Electronics Integration · SCADA/HMI · Predictive Maintenance · Cloud-Native Architecture**

---

## Author

**Shrenica Chawda A**
Electronics & Communication Engineering
BESS and EMS Intern @ 
ASHOK LEYLAND

`BESS` · `EMS` · `Battery Systems` · `Power Electronics` · `Embedded Systems` · `IIoT` · `Industrial Automation` · `EV Technologies`

---
