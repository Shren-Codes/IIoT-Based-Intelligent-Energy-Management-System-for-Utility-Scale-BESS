# IIoT-Based Intelligent Energy Management System (EMS) for Utility-Scale Battery Energy Storage Systems (BESS)

> **Predictive Maintenance · Edge Analytics · Cyber-Secure Industrial Communication**

---

## Table of Contents

1. [High-Level System Architecture](#1-high-level-system-architecture)
2. [End-to-End Data Flow](#2-end-to-end-data-flow)
3. [Hardware Architecture](#3-hardware-architecture)
4. [Software Architecture](#4-software-architecture)
5. [Edge Computing Architecture](#5-edge-computing-architecture)
6. [Cloud Architecture](#6-cloud-architecture)
7. [Communication Protocols](#7-communication-protocols)
8. [AI/ML Architecture](#8-aiml-architecture)
9. [Cybersecurity Architecture](#9-cybersecurity-architecture)
10. [Database Architecture](#10-database-architecture)
11. [Dashboard Architecture](#11-dashboard-architecture)
12. [API Architecture](#12-api-architecture)
13. [Folder Structure](#13-folder-structure)
14. [Technology Stack](#14-technology-stack)
15. [Module Breakdown (38 Modules)](#15-module-breakdown-38-modules)
16. [Development Roadmap](#16-development-roadmap)
17. [Module Interaction Map](#17-module-interaction-map)
18. [Future Enhancements](#18-future-enhancements)

---

## 1. High-Level System Architecture

The system follows a **four-tier ISA-95 / Purdue Model** architecture adapted for modern IIoT, with clear separation between field-level instrumentation, edge processing, enterprise cloud, and operator interfaces.

```mermaid
graph TB
    subgraph "Tier 0 — Field Instrumentation"
        S1["Battery Cell/Module Sensors<br/>(Voltage, Current, Temp)"]
        S2["BMS Controllers<br/>(Modbus TCP / CAN)"]
        S3["PCS / Inverter<br/>(Power Conversion System)"]
        S4["HVAC / Thermal Mgmt"]
        S5["Fire Detection & Suppression"]
        S6["Grid Meter / CT/PT"]
    end

    subgraph "Tier 1 — Edge Computing Layer"
        E1["Edge Gateway<br/>(Protocol Translation)"]
        E2["Edge Analytics Engine<br/>(Real-time Inference)"]
        E3["Local SCADA / HMI"]
        E4["OPC UA Server"]
        E5["Edge Data Buffer<br/>(Store & Forward)"]
    end

    subgraph "Tier 2 — Communication & Security"
        C1["MQTT Broker<br/>(EMQX / HiveMQ)"]
        C2["VPN / TLS 1.3 Tunnel"]
        C3["Firewall / DMZ"]
        C4["Identity & Certificate Mgmt"]
    end

    subgraph "Tier 3 — Cloud / Enterprise Platform"
        CL1["Ingestion Pipeline<br/>(Kafka / NATS)"]
        CL2["Time-Series DB<br/>(TimescaleDB)"]
        CL3["AI/ML Platform<br/>(Training & Serving)"]
        CL4["Application Services<br/>(REST/gRPC APIs)"]
        CL5["Event Engine<br/>(Alarms & Notifications)"]
        CL6["Digital Twin Engine"]
    end

    subgraph "Tier 4 — Presentation & Integration"
        D1["Operator Dashboard<br/>(React + Grafana)"]
        D2["Mobile App<br/>(Flutter)"]
        D3["External APIs<br/>(Grid Operator / ISO)"]
        D4["Reporting Engine"]
    end

    S1 & S2 & S3 & S4 & S5 & S6 --> E1
    E1 --> E2 & E4 & E5
    E2 --> E3
    E4 --> C1
    E5 --> C1
    C1 --> C2 --> C3 --> CL1
    C4 -.-> C1 & C2 & C3
    CL1 --> CL2 & CL3 & CL5
    CL2 --> CL4 & CL6
    CL3 --> CL4
    CL4 --> D1 & D2 & D3
    CL5 --> D1 & D2
    CL6 --> D1
    D4 --> D1
```

### Architectural Principles

| Principle | Implementation |
|---|---|
| **Defense in Depth** | DMZ, mutual TLS, certificate-based auth at every tier |
| **Edge-First Processing** | Sub-100ms safety decisions at edge; cloud for analytics |
| **Loose Coupling** | Message-driven architecture (MQTT, Kafka) between tiers |
| **Horizontal Scalability** | Stateless microservices, container orchestration |
| **Fail-Safe Operation** | Edge autonomy during cloud disconnection (store-and-forward) |
| **Standards Compliance** | IEC 62850, IEC 61850, IEEE 2030.2.1, NERC CIP |

---

## 2. End-to-End Data Flow

```mermaid
sequenceDiagram
    participant BMS as BMS / Sensors
    participant GW as Edge Gateway
    participant EA as Edge Analytics
    participant MQTT as MQTT Broker
    participant KF as Kafka Pipeline
    participant TSDB as TimescaleDB
    participant ML as ML Serving
    participant API as API Gateway
    participant UI as Dashboard

    BMS->>GW: Modbus TCP / CAN Bus<br/>(100ms polling)
    GW->>GW: Protocol normalization<br/>(→ Unified Telemetry Schema)
    GW->>EA: Real-time stream<br/>(ZeroMQ IPC)
    EA->>EA: Edge inference<br/>(anomaly detection, SoC/SoH)
    EA-->>GW: Safety interlock commands<br/>(if critical)
    GW->>MQTT: Publish telemetry<br/>(QoS 1, TLS 1.3)
    MQTT->>KF: Bridge → Kafka topic<br/>(bess.telemetry.raw)
    KF->>TSDB: Stream processing<br/>(Flink/Benthos) → Insert
    KF->>ML: Feature extraction<br/>(bess.features.windowed)
    ML->>TSDB: Predictions stored<br/>(SoH forecast, RUL)
    ML->>KF: Alerts → bess.alerts topic
    KF->>API: Event-driven notification
    API->>UI: WebSocket push<br/>(real-time updates)
    UI->>API: REST queries<br/>(historical data)
    API->>TSDB: SQL query
    TSDB->>API: Result set
    API->>UI: JSON response
```

### Data Flow Specifications

| Segment | Protocol | Payload Format | Frequency | Latency Target |
|---|---|---|---|---|
| BMS → Edge Gateway | Modbus TCP / CAN 2.0B | Raw registers/frames | 100ms – 1s | < 10ms |
| Edge Gateway → Edge Analytics | ZeroMQ (IPC) | Protobuf | 100ms | < 5ms |
| Edge → MQTT Broker | MQTT 5.0 (TLS 1.3) | JSON / CBOR | 1s – 5s | < 50ms |
| MQTT → Kafka | Kafka Connect (MQTT Source) | Avro (Schema Registry) | 1s | < 100ms |
| Kafka → TimescaleDB | Flink / Benthos sink | SQL INSERT (batch) | 5s micro-batch | < 500ms |
| Kafka → ML Serving | Kafka consumer group | Avro → Tensor | 30s windows | < 2s |
| API → Dashboard | REST + WebSocket | JSON | On-demand / 1s push | < 200ms |

### Telemetry Data Schema (Unified)

```json
{
  "schema_version": "2.1.0",
  "site_id": "BESS-SITE-001",
  "rack_id": "RACK-01",
  "module_id": "MOD-04",
  "timestamp_utc": "2026-07-13T04:27:44.123Z",
  "measurements": {
    "cell_voltages_mv": [3412, 3410, 3415, ...],
    "cell_temperatures_c": [28.3, 28.5, 29.1, ...],
    "module_current_a": 125.7,
    "module_voltage_v": 54.8,
    "soc_percent": 72.3,
    "soh_percent": 96.1
  },
  "pcs_data": {
    "ac_power_kw": 245.6,
    "dc_bus_voltage_v": 800.2,
    "grid_frequency_hz": 50.01,
    "power_factor": 0.98
  },
  "environmental": {
    "ambient_temp_c": 35.2,
    "humidity_percent": 62.1,
    "hvac_status": "COOLING_ACTIVE"
  },
  "metadata": {
    "edge_node_id": "EDGE-GW-01",
    "sequence_num": 1048576,
    "quality_flags": "0x0000"
  }
}
```

---

## 3. Hardware Architecture

### 3.1 Field-Level Hardware

```mermaid
graph LR
    subgraph "Battery Container (20ft ISO)"
        subgraph "Rack 1..N"
            CELL["LFP/NMC Cell Stack<br/>280Ah × 16S"]
            CMU["Cell Monitoring Unit<br/>(ADC + NTC thermistors)"]
            BMU["Battery Module Unit<br/>(Modbus RTU slave)"]
        end
        RBMS["Rack BMS<br/>(ARM Cortex-M7)<br/>Modbus TCP gateway"]
        CONTACTOR["DC Contactor<br/>(Emergency disconnect)"]
        FIRE["Fire Detection<br/>(Off-gas + thermal)"]
    end

    subgraph "PCS Skid"
        INV["Bidirectional Inverter<br/>(SMA / Sungrow / ABB)<br/>Modbus TCP"]
        XFMR["Step-up Transformer<br/>(0.4kV → 33kV)"]
        METER["Grid Meter<br/>(IEC 62056 / Modbus)"]
    end

    subgraph "Control Room"
        EDGE["Edge Computing Node"]
        HMI["Local HMI Panel<br/>(15-inch touch)"]
        NET["Industrial Switch<br/>(Managed, VLAN)"]
        UPS["UPS (30 min backup)"]
    end

    CMU --> BMU
    BMU --> RBMS
    RBMS --> NET
    CONTACTOR --> RBMS
    FIRE --> RBMS
    INV --> NET
    METER --> NET
    NET --> EDGE
    EDGE --> HMI
    UPS --> EDGE & NET
```

### 3.2 Edge Computing Node Specifications

| Component | Specification | Justification |
|---|---|---|
| **Platform** | NVIDIA Jetson Orin Nano (8GB) or Advantech UNO-2484G | GPU for edge ML inference; industrial temp range (-20°C to 60°C) |
| **CPU** | ARM Cortex-A78AE (6-core) or Intel i5-1235U | Sufficient for protocol translation + edge analytics |
| **RAM** | 8–16 GB LPDDR5 | Concurrent model inference + data buffering |
| **Storage** | 256 GB NVMe SSD + 1TB HDD | SSD for OS/models; HDD for store-and-forward buffer |
| **Networking** | 2× GbE (field VLAN + uplink), 1× 4G/5G modem | Network segmentation + cellular failover |
| **I/O** | 4× RS-485, 2× CAN, 8× DI, 4× DO | Direct sensor interfacing where needed |
| **OS** | Ubuntu 22.04 LTS (hardened) or Yocto Linux | Long-term support, container runtime support |
| **Power** | 24V DC, 65W max, wide-input (9–36V) | Industrial power compatibility |

### 3.3 Network Topology

```mermaid
graph TB
    subgraph "OT Network (Field VLAN 10)"
        BMS1["Rack BMS 1<br/>192.168.10.11"]
        BMS2["Rack BMS 2<br/>192.168.10.12"]
        PCS["PCS<br/>192.168.10.20"]
        METER["Meter<br/>192.168.10.30"]
        HVAC["HVAC<br/>192.168.10.40"]
    end

    subgraph "Edge VLAN 20"
        EDGE["Edge Node<br/>192.168.20.1"]
        HMI2["Local HMI<br/>192.168.20.2"]
    end

    subgraph "DMZ VLAN 30"
        FW["Industrial Firewall<br/>(Palo Alto / Fortinet)"]
        MQTT2["MQTT Broker<br/>(Edge instance)"]
    end

    subgraph "WAN / Cloud"
        VPN["IPsec VPN / WireGuard"]
        CLOUD["Cloud Platform"]
    end

    BMS1 & BMS2 & PCS & METER & HVAC --> SW1["Managed Switch<br/>(VLAN Trunk)"]
    SW1 --> EDGE
    EDGE --> HMI2
    EDGE --> FW
    FW --> MQTT2
    MQTT2 --> VPN --> CLOUD
```

---

## 4. Software Architecture

### 4.1 Layered Architecture (Clean Architecture Variant)

```mermaid
graph TB
    subgraph "Presentation Layer"
        WEB["Web Dashboard<br/>(React 18)"]
        MOB["Mobile App<br/>(Flutter)"]
        GF["Grafana<br/>(Operational Panels)"]
    end

    subgraph "API Layer"
        GW["API Gateway<br/>(Kong / Traefik)"]
        REST["REST API<br/>(FastAPI)"]
        WS["WebSocket Server<br/>(Real-time Push)"]
        GRPC["gRPC Services<br/>(Internal)"]
    end

    subgraph "Application / Domain Layer"
        EMS["EMS Core Engine"]
        PRED["Predictive Maintenance"]
        OPT["Energy Optimization"]
        ALARM["Alarm Management"]
        DT["Digital Twin"]
        SCHED["Dispatch Scheduler"]
        REPORT["Reporting Engine"]
    end

    subgraph "Infrastructure Layer"
        TSDB2["TimescaleDB"]
        PG["PostgreSQL"]
        RD["Redis"]
        KF2["Kafka"]
        S3["Object Storage<br/>(MinIO / S3)"]
        VAULT["HashiCorp Vault"]
    end

    WEB & MOB & GF --> GW
    GW --> REST & WS & GRPC
    REST & WS & GRPC --> EMS & PRED & OPT & ALARM & DT & SCHED & REPORT
    EMS & PRED & OPT & ALARM & DT & SCHED & REPORT --> TSDB2 & PG & RD & KF2 & S3 & VAULT
```

### 4.2 Microservices Decomposition

| Service | Responsibility | Language | Port |
|---|---|---|---|
| `svc-gateway` | API routing, rate limiting, auth | Go | 8000 |
| `svc-telemetry-ingestion` | Kafka consumer, TSDB writer | Rust | 8001 |
| `svc-ems-core` | SoC/SoH calculation, dispatch logic | Python | 8002 |
| `svc-predictive-maintenance` | ML model serving, RUL prediction | Python | 8003 |
| `svc-alarm-engine` | Rule engine, notification dispatch | Go | 8004 |
| `svc-energy-optimizer` | Economic dispatch, arbitrage | Python | 8005 |
| `svc-digital-twin` | Physics-based battery simulation | Python / Julia | 8006 |
| `svc-reporting` | PDF/CSV generation, compliance reports | Python | 8007 |
| `svc-asset-management` | Equipment registry, maintenance logs | Python | 8008 |
| `svc-auth` | OAuth2 / OIDC, RBAC | Go | 8009 |
| `svc-audit-log` | Immutable audit trail | Go | 8010 |
| `svc-notification` | Email, SMS, PagerDuty integration | Python | 8011 |
| `svc-config-manager` | Dynamic configuration, feature flags | Go | 8012 |

### 4.3 Event-Driven Architecture

```mermaid
graph LR
    subgraph "Kafka Topics"
        T1["bess.telemetry.raw"]
        T2["bess.telemetry.normalized"]
        T3["bess.features.windowed"]
        T4["bess.predictions"]
        T5["bess.alarms"]
        T6["bess.commands"]
        T7["bess.audit"]
    end

    ING["Ingestion Service"] -->|produce| T1
    NORM["Normalization<br/>(Stream Processor)"] -->|consume| T1
    NORM -->|produce| T2
    FEAT["Feature Engine"] -->|consume| T2
    FEAT -->|produce| T3
    MLSVC["ML Serving"] -->|consume| T3
    MLSVC -->|produce| T4
    ALARM2["Alarm Engine"] -->|consume| T2 & T4
    ALARM2 -->|produce| T5
    API2["API Service"] -->|consume| T4 & T5
    CMD["Command Service"] -->|produce| T6
    EDGE2["Edge Gateway"] -->|consume| T6
    ALL["All Services"] -->|produce| T7
```

---

## 5. Edge Computing Architecture

### 5.1 Edge Software Stack

```mermaid
graph TB
    subgraph "Edge Node Software Stack"
        subgraph "Application Layer"
            PA["Protocol Adapters<br/>(Modbus, CAN, OPC UA)"]
            EP["Edge Processing Pipeline"]
            EI["Edge Inference Engine<br/>(ONNX Runtime / TensorRT)"]
            SF["Store & Forward Buffer"]
            LH["Local HMI Server"]
        end

        subgraph "Middleware"
            EMQ["Edge MQTT Broker<br/>(Mosquitto)"]
            ZMQ["ZeroMQ Bus<br/>(Inter-process)"]
            CONT["Container Runtime<br/>(Podman / Docker)"]
        end

        subgraph "OS & Platform"
            OS["Ubuntu 22.04 LTS<br/>(CIS hardened)"]
            WG["WireGuard VPN"]
            TPM["TPM 2.0 Integration"]
            WD["Hardware Watchdog"]
        end
    end

    PA --> ZMQ
    ZMQ --> EP & EI & SF
    EP --> EMQ
    EI --> EP
    SF --> EMQ
    LH --> ZMQ
    EMQ --> WG
```

### 5.2 Edge Analytics Pipeline

| Stage | Function | Latency Budget | Technology |
|---|---|---|---|
| **1. Acquisition** | Poll BMS/PCS registers via Modbus TCP | 10ms | Python (pymodbus) / Rust |
| **2. Normalization** | Unit conversion, quality tagging, timestamp alignment | 2ms | Rust |
| **3. Windowing** | Sliding window (5s, 30s, 5min) feature computation | 5ms | Rust (polars) |
| **4. Edge Inference** | Anomaly detection (Isolation Forest), SoC estimation | 20ms | ONNX Runtime (C++) |
| **5. Safety Logic** | Threshold checks, rate-of-change guards, interlock logic | 1ms | Rust (deterministic) |
| **6. Aggregation** | Downsample for cloud transmission (1s → 5s) | 5ms | Rust |
| **7. Publish** | MQTT publish with QoS 1 | 10ms | Paho MQTT (C) |
| **Total** | | **< 53ms** | |

### 5.3 Edge ML Models (Deployed via ONNX)

| Model | Purpose | Input Features | Update Cadence |
|---|---|---|---|
| Cell Anomaly Detector | Detect voltage/temp outliers per cell | Cell V, T, ΔV, ΔT (window) | Monthly |
| Fast SoC Estimator | Real-time State of Charge | V, I, T, dV/dI | Quarterly |
| Thermal Runaway Predictor | Early warning (< 60s) | dT/dt, off-gas, impedance | Bi-annually |
| Power Quality Classifier | Grid event detection | V_rms, f, THD, PF | Quarterly |

### 5.4 Store-and-Forward Mechanism

```
┌─────────────────────────────────────────────────────┐
│ Store-and-Forward Buffer                            │
│                                                     │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐      │
│  │ SQLite   │───>│ Priority │───>│ MQTT     │      │
│  │ WAL DB   │    │ Queue    │    │ Publisher │      │
│  │ (1TB)    │    │ Engine   │    │          │      │
│  └──────────┘    └──────────┘    └──────────┘      │
│                                                     │
│  Priority Levels:                                   │
│  P0 (Critical) — Alarms, safety events    → 0ms    │
│  P1 (High)     — Real-time telemetry      → 1s     │
│  P2 (Normal)   — Aggregated metrics       → 5s     │
│  P3 (Low)      — Diagnostic logs          → 60s    │
│                                                     │
│  Buffer Capacity: 72 hours @ full telemetry rate    │
│  Compression: LZ4 (3:1 ratio typical)               │
│  Replay: Ordered, deduplicated, with backpressure   │
└─────────────────────────────────────────────────────┘
```

---

## 6. Cloud Architecture

### 6.1 Cloud Platform Design (Cloud-Agnostic, Kubernetes-Native)

```mermaid
graph TB
    subgraph "Ingress"
        LB["Load Balancer<br/>(NGINX / Envoy)"]
        CERT["Cert Manager<br/>(Let's Encrypt)"]
    end

    subgraph "Kubernetes Cluster"
        subgraph "Namespace: ingestion"
            KF3["Kafka Cluster<br/>(3 brokers, KRaft)"]
            SR["Schema Registry<br/>(Confluent)"]
            FLINK["Flink Jobs<br/>(Stream Processing)"]
        end

        subgraph "Namespace: services"
            SVC["Microservices<br/>(13 services)"]
            GRPC2["gRPC Mesh<br/>(Linkerd)"]
        end

        subgraph "Namespace: ml"
            MLFLOW["MLflow<br/>(Model Registry)"]
            SERVE["TorchServe / Triton<br/>(Inference)"]
            TRAIN["Training Jobs<br/>(Argo Workflows)"]
        end

        subgraph "Namespace: data"
            TS["TimescaleDB<br/>(HA, 2 replicas)"]
            PG2["PostgreSQL 16<br/>(App metadata)"]
            RD2["Redis Cluster<br/>(Cache + PubSub)"]
            MINIO["MinIO<br/>(Object Storage)"]
        end

        subgraph "Namespace: monitoring"
            PROM["Prometheus"]
            GRAF2["Grafana"]
            LOKI["Loki<br/>(Log aggregation)"]
            TEMPO["Tempo<br/>(Distributed tracing)"]
            ALERT["Alertmanager"]
        end
    end

    LB --> KF3 & SVC
    CERT --> LB
    KF3 --> FLINK --> TS
    KF3 --> SERVE
    SVC --> TS & PG2 & RD2 & MINIO
    SERVE --> SVC
    MLFLOW --> SERVE
    PROM --> SVC & KF3 & TS
    ALERT --> PROM
```

### 6.2 Infrastructure Sizing (Reference: 100 MW / 400 MWh Site)

| Component | Specification | Scaling Notes |
|---|---|---|
| Kafka | 3 brokers, 32 GB RAM, 1TB NVMe each | 50k messages/sec sustained |
| TimescaleDB | 2 nodes (primary + replica), 64 GB RAM, 4TB SSD | 6-month hot, S3 tiering for cold |
| PostgreSQL | 1 primary + 1 replica, 16 GB RAM | Application metadata only |
| Redis | 3-node cluster, 8 GB RAM each | Session cache, real-time state |
| ML Serving | 2 GPU nodes (T4), 32 GB RAM | Model A/B testing |
| App Services | 6 nodes, 8 vCPU, 16 GB RAM each | Auto-scaling 4–12 nodes |

### 6.3 Data Retention Policy

| Data Tier | Retention | Storage | Query Latency |
|---|---|---|---|
| **Hot** (raw telemetry) | 7 days | TimescaleDB (SSD) | < 50ms |
| **Warm** (1-min aggregates) | 6 months | TimescaleDB (HDD) | < 200ms |
| **Cold** (hourly aggregates) | 5 years | Object Storage (S3/MinIO) | < 5s |
| **Archive** (compliance) | 10 years | Glacier / tape | Minutes |

---

## 7. Communication Protocols

### 7.1 Protocol Stack

```mermaid
graph TB
    subgraph "Field Level (L0-L1)"
        MOD["Modbus TCP<br/>Port 502"]
        CAN["CAN Bus 2.0B<br/>250/500 kbps"]
        DNPS["DNP3<br/>(Grid protection)"]
    end

    subgraph "Edge Level (L2)"
        OPC["OPC UA<br/>Port 4840<br/>(Pub/Sub + Client/Server)"]
        ZMQ2["ZeroMQ<br/>(IPC / TCP)"]
    end

    subgraph "Site-to-Cloud (L3)"
        MQTT3["MQTT 5.0<br/>Port 8883 (TLS)"]
        AMQP["AMQP 1.0<br/>(Fallback)"]
    end

    subgraph "Cloud Internal (L4)"
        KF4["Kafka<br/>Port 9093 (mTLS)"]
        GRPC3["gRPC<br/>(Service mesh)"]
        HTTP["REST/HTTP2<br/>(External APIs)"]
    end

    MOD & CAN --> OPC
    DNPS --> OPC
    OPC --> MQTT3
    ZMQ2 --> MQTT3
    MQTT3 --> KF4
    KF4 --> GRPC3 --> HTTP
```

### 7.2 Modbus TCP Configuration

| Parameter | Value | Notes |
|---|---|---|
| Polling Interval | 100ms (critical), 1s (standard) | Configurable per register group |
| Timeout | 500ms | 3 retries before alarm |
| Max Connections | 5 per BMS | Connection pooling |
| Register Map | Custom + SunSpec (Model 124, 160) | Documented in register_map.yaml |
| Data Types | INT16, UINT16, FLOAT32 (2-reg) | Big-endian byte order |

### 7.3 MQTT 5.0 Topic Hierarchy

```
bess/
├── {site_id}/
│   ├── telemetry/
│   │   ├── {rack_id}/raw          # QoS 1, 1s interval
│   │   ├── {rack_id}/aggregated   # QoS 1, 5s interval
│   │   └── pcs/metrics            # QoS 1, 1s interval
│   ├── alarms/
│   │   ├── active                 # QoS 2, retained
│   │   ├── acknowledged           # QoS 1
│   │   └── history                # QoS 0
│   ├── commands/
│   │   ├── {rack_id}/control      # QoS 2, response topic set
│   │   └── pcs/setpoint           # QoS 2
│   ├── status/
│   │   ├── edge/heartbeat         # QoS 0, 10s, retained
│   │   └── edge/health            # QoS 1, 60s, retained
│   └── config/
│       ├── update                 # QoS 2
│       └── current                # QoS 1, retained
```

### 7.4 OPC UA Information Model

```
Root
└── Objects
    └── BESS_Site
        ├── Properties
        │   ├── SiteId (String)
        │   ├── Capacity_MWh (Double)
        │   └── CommissionDate (DateTime)
        ├── BatterySystem
        │   ├── Rack[0..N]
        │   │   ├── Module[0..M]
        │   │   │   ├── CellVoltages (Float[])
        │   │   │   ├── CellTemperatures (Float[])
        │   │   │   ├── Current_A (Float)
        │   │   │   └── Status (Enum: NORMAL|WARNING|FAULT)
        │   │   ├── SoC_Percent (Float)
        │   │   ├── SoH_Percent (Float)
        │   │   └── Alarms (AlarmCondition[])
        │   └── AggregateMetrics
        │       ├── TotalEnergy_kWh (Double)
        │       ├── AvgTemperature_C (Float)
        │       └── SystemStatus (Enum)
        ├── PowerConversionSystem
        │   ├── ActivePower_kW (Float)
        │   ├── ReactivePower_kVAr (Float)
        │   ├── GridFrequency_Hz (Float)
        │   └── Setpoints (Method: SetActivePower)
        └── ThermalManagement
            ├── HVAC_Status (Enum)
            ├── AmbientTemp_C (Float)
            └── CoolantFlow_LPM (Float)
```

---

## 8. AI/ML Architecture

### 8.1 ML System Design

```mermaid
graph TB
    subgraph "Data Pipeline"
        RAW["Raw Telemetry<br/>(TimescaleDB)"]
        FE["Feature Engineering<br/>(dbt + Python)"]
        FS["Feature Store<br/>(Feast)"]
        LABEL["Labeling Pipeline<br/>(Maintenance logs)"]
    end

    subgraph "Training Pipeline"
        EXP["Experiment Tracking<br/>(MLflow)"]
        TRAIN2["Training Orchestration<br/>(Argo Workflows)"]
        VAL["Validation & Testing"]
        REG["Model Registry<br/>(MLflow)"]
    end

    subgraph "Serving Infrastructure"
        A_B["A/B Test Router"]
        CLOUD_SERVE["Cloud Inference<br/>(Triton / TorchServe)"]
        EDGE_SERVE["Edge Inference<br/>(ONNX Runtime)"]
        MON["Model Monitoring<br/>(Evidently AI)"]
    end

    RAW --> FE --> FS
    LABEL --> FS
    FS --> TRAIN2
    TRAIN2 --> EXP & VAL
    VAL --> REG
    REG --> A_B
    A_B --> CLOUD_SERVE & EDGE_SERVE
    CLOUD_SERVE & EDGE_SERVE --> MON
    MON -->|drift detected| TRAIN2
```

### 8.2 Model Portfolio

| # | Model | Algorithm | Input Features | Output | Deployment | Retraining |
|---|---|---|---|---|---|---|
| 1 | **SoC Estimator** | Extended Kalman Filter + LSTM hybrid | V, I, T, dV/dt, cycle count | SoC (%) ± 2% | Edge | Quarterly |
| 2 | **SoH Predictor** | Gradient Boosted Trees (XGBoost) | Capacity fade, impedance trend, cycle count, calendar age | SoH (%) | Cloud | Monthly |
| 3 | **RUL Forecaster** | Temporal Fusion Transformer (TFT) | SoH trajectory, operating profile, temperature history | RUL (days) ± 30d | Cloud | Monthly |
| 4 | **Cell Anomaly Detector** | Isolation Forest + Autoencoder ensemble | Cell ΔV, ΔT, impedance deviation | Anomaly score [0,1] | Edge | Monthly |
| 5 | **Thermal Runaway EWS** | 1D-CNN on multivariate time series | dT/dt, off-gas VOC, impedance spike, voltage drop | Risk level (0–4) | Edge | Bi-annually |
| 6 | **Energy Price Forecaster** | LightGBM + attention mechanism | Historical prices, weather, demand forecast, calendar features | Price ($/MWh) 24h ahead | Cloud | Weekly |
| 7 | **Optimal Dispatch** | Deep Reinforcement Learning (SAC) | SoC, price forecast, grid signal, degradation cost | Charge/discharge schedule | Cloud | Monthly |
| 8 | **Power Quality Classifier** | Random Forest | V_rms, freq, THD, transient features | Event type (sag/swell/harmonic) | Edge | Quarterly |
| 9 | **Capacity Fade Model** | Physics-informed Neural Network (PINN) | Cycle data, temperature, C-rate, DoD | Capacity trajectory | Cloud | Quarterly |
| 10 | **Predictive Maintenance Scheduler** | Survival Analysis (Cox PH + DeepSurv) | Component age, operating hours, anomaly history, environmental stress | Failure probability, optimal maintenance window | Cloud | Monthly |

### 8.3 Feature Engineering Pipeline

```python
# Feature groups (conceptual — not executable code)
FEATURE_GROUPS = {
    "cell_level": {
        "window_sizes": ["5s", "1min", "5min", "1hr"],
        "features": [
            "mean", "std", "min", "max", "skew", "kurtosis",
            "rate_of_change", "delta_from_mean",
            "inter_cell_voltage_spread", "inter_cell_temp_spread"
        ]
    },
    "module_level": {
        "features": [
            "coulomb_counting_soc", "ocv_soc",
            "energy_throughput_kwh", "ah_throughput",
            "avg_c_rate", "depth_of_discharge",
            "capacity_fade_rate", "impedance_growth_rate"
        ]
    },
    "system_level": {
        "features": [
            "total_power_kw", "grid_frequency_deviation",
            "power_factor", "round_trip_efficiency",
            "ambient_temp_trend", "hvac_duty_cycle"
        ]
    },
    "derived": {
        "features": [
            "incremental_capacity_dQdV",
            "differential_voltage_dVdQ",
            "electrochemical_impedance_estimate",
            "calendar_aging_factor",
            "cycle_aging_factor"
        ]
    }
}
```

---

## 9. Cybersecurity Architecture

### 9.1 Defense-in-Depth Model (IEC 62443 Aligned)

```mermaid
graph TB
    subgraph "Zone 1: Field Network (SL-1)"
        F1["BMS / PCS Devices"]
        F2["Unmanaged protocols<br/>(Modbus, CAN)"]
    end

    subgraph "Zone 2: Edge / Control (SL-2)"
        E1_2["Edge Gateway"]
        E2_2["Local SCADA"]
        E3_2["OPC UA Server<br/>(Signed & Encrypted)"]
    end

    subgraph "Conduit: DMZ (SL-3)"
        D1["Data Diode<br/>(Unidirectional for critical)"]
        D2["Industrial Firewall<br/>(Stateful + DPI)"]
        D3["Reverse Proxy<br/>(TLS Termination)"]
    end

    subgraph "Zone 3: Enterprise / Cloud (SL-3/4)"
        CL_SEC["SIEM / SOC"]
        CL_IAM["IAM + MFA"]
        CL_VAULT["Secrets Management"]
        CL_PKI["PKI / CA"]
    end

    F1 --> F2 --> E1_2
    E1_2 --> E3_2
    E3_2 --> D2
    D1 --> D2
    D2 --> D3 --> CL_SEC & CL_IAM & CL_VAULT
    CL_PKI -.->|certificates| E3_2 & D2 & D3
```

### 9.2 Security Controls Matrix

| Layer | Control | Implementation | Standard |
|---|---|---|---|
| **Physical** | Tamper detection, locked enclosures | Hardware intrusion sensors on edge nodes | IEC 62443-3-3 |
| **Network** | Segmentation, VLAN isolation | Managed switches, firewall rules per zone | NERC CIP-005 |
| **Network** | Encrypted transport | TLS 1.3 (MQTT), mTLS (Kafka, gRPC) | NIST SP 800-52 |
| **Network** | Intrusion detection | Suricata IDS on DMZ, OT-specific rules | IEC 62443-3-3 |
| **Host** | OS hardening | CIS Benchmark Level 2, SELinux enforcing | CIS Benchmarks |
| **Host** | Integrity monitoring | AIDE (file integrity), Tripwire | NERC CIP-007 |
| **Application** | Authentication | OAuth 2.0 + OIDC (Keycloak), MFA for operators | IEC 62443-3-3 |
| **Application** | Authorization | Attribute-Based Access Control (ABAC) | IEC 62351 |
| **Application** | Input validation | JSON Schema validation, parameterized queries | OWASP Top 10 |
| **Data** | Encryption at rest | AES-256 (database TDE), LUKS for edge storage | FIPS 140-2 |
| **Data** | Encryption in transit | TLS 1.3 everywhere, certificate pinning | NIST SP 800-52 |
| **Data** | Audit logging | Append-only audit log, WORM compliance | NERC CIP-007 |
| **Identity** | Certificate management | HashiCorp Vault PKI, auto-rotation (90d) | IEC 62351 |
| **Identity** | Device identity | X.509 device certificates, TPM-bound keys | IEEE 802.1AR |
| **Monitoring** | Security monitoring | Wazuh SIEM, OT anomaly detection | IEC 62443-3-3 |
| **Recovery** | Incident response | Automated playbooks (TheHive + Cortex) | NIST CSF |

### 9.3 Certificate Architecture

```
Root CA (Offline, HSM-protected)
├── Intermediate CA — OT Devices
│   ├── Edge Gateway Cert (2-year, auto-renew at 60d)
│   ├── OPC UA Server Cert
│   └── MQTT Client Certs (per device)
├── Intermediate CA — Services
│   ├── Kafka Broker Certs (mTLS)
│   ├── API Server Certs
│   └── gRPC Service Certs
└── Intermediate CA — Users
    ├── Operator Certs (smart card / MFA)
    └── Service Account Tokens (short-lived, 1h)
```

### 9.4 RBAC Model

| Role | Permissions | MFA Required |
|---|---|---|
| **Operator** | View dashboards, acknowledge alarms, view reports | Yes |
| **Engineer** | Operator + modify setpoints, configure alarms, export data | Yes |
| **Administrator** | Engineer + user management, system configuration | Yes (Hardware token) |
| **ML Engineer** | View data, deploy models, access ML pipeline | Yes |
| **Auditor** | Read-only access to all logs and audit trails | Yes |
| **Edge Service Account** | Publish telemetry, subscribe to commands (machine identity) | Certificate-based |
| **API Service Account** | Internal service-to-service communication | mTLS |

---

## 10. Database Architecture

### 10.1 Polyglot Persistence Strategy

```mermaid
graph LR
    subgraph "TimescaleDB (Time-Series)"
        TS1["raw_telemetry<br/>(hypertable, 7d retention)"]
        TS2["agg_1min<br/>(continuous aggregate)"]
        TS3["agg_1hr<br/>(continuous aggregate)"]
        TS4["predictions<br/>(model outputs)"]
        TS5["alarms_timeseries<br/>(event timestamps)"]
    end

    subgraph "PostgreSQL 16 (Relational)"
        PG1["sites<br/>(site configuration)"]
        PG2_2["assets<br/>(equipment registry)"]
        PG3["users<br/>(auth & RBAC)"]
        PG4["maintenance_logs"]
        PG5["alarm_definitions"]
        PG6["audit_trail"]
    end

    subgraph "Redis Cluster (Cache)"
        RD1["latest_state<br/>(current SoC, power)"]
        RD2["session_cache"]
        RD3["rate_limiting"]
        RD4["pub/sub<br/>(real-time events)"]
    end

    subgraph "MinIO / S3 (Object)"
        S1_2["ml_models/<br/>(versioned ONNX/PT)"]
        S2_2["reports/<br/>(generated PDFs)"]
        S3_2["raw_exports/<br/>(Parquet archives)"]
        S4_2["firmware/<br/>(OTA updates)"]
    end
```

### 10.2 TimescaleDB Schema (Core Tables)

```sql
-- Hypertable: Raw telemetry (partitioned by time + rack_id)
CREATE TABLE raw_telemetry (
    ts          TIMESTAMPTZ     NOT NULL,
    site_id     TEXT            NOT NULL,
    rack_id     TEXT            NOT NULL,
    module_id   TEXT            NOT NULL,
    cell_voltages_mv    SMALLINT[],
    cell_temperatures_c REAL[],
    module_current_a    REAL,
    module_voltage_v    REAL,
    soc_percent         REAL,
    soh_percent         REAL,
    pcs_active_power_kw REAL,
    pcs_reactive_kvar   REAL,
    grid_frequency_hz   REAL,
    ambient_temp_c      REAL,
    quality_flags       INTEGER     DEFAULT 0,
    edge_node_id        TEXT,
    sequence_num        BIGINT
);

SELECT create_hypertable('raw_telemetry', 'ts',
    partitioning_column => 'rack_id',
    number_partitions => 4,
    chunk_time_interval => INTERVAL '1 day'
);

-- Continuous aggregate: 1-minute rollups
CREATE MATERIALIZED VIEW agg_1min
WITH (timescaledb.continuous) AS
SELECT
    time_bucket('1 minute', ts) AS bucket,
    site_id, rack_id,
    AVG(module_voltage_v)   AS avg_voltage,
    AVG(module_current_a)   AS avg_current,
    AVG(soc_percent)        AS avg_soc,
    MIN(soc_percent)        AS min_soc,
    MAX(soc_percent)        AS max_soc,
    AVG(ambient_temp_c)     AS avg_ambient_temp,
    MAX(pcs_active_power_kw) AS peak_power_kw,
    AVG(pcs_active_power_kw) AS avg_power_kw
FROM raw_telemetry
GROUP BY bucket, site_id, rack_id;

-- Retention policy
SELECT add_retention_policy('raw_telemetry', INTERVAL '7 days');
SELECT add_retention_policy('agg_1min', INTERVAL '180 days');
```

### 10.3 PostgreSQL Schema (Key Tables)

```sql
-- Asset management
CREATE TABLE assets (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    site_id         TEXT NOT NULL REFERENCES sites(id),
    asset_type      TEXT NOT NULL CHECK (asset_type IN ('rack','module','pcs','hvac','meter','transformer')),
    serial_number   TEXT UNIQUE NOT NULL,
    manufacturer    TEXT,
    model           TEXT,
    firmware_version TEXT,
    commission_date DATE,
    warranty_expiry DATE,
    location_json   JSONB,
    metadata        JSONB,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- Alarm definitions (ISA-18.2 compliant)
CREATE TABLE alarm_definitions (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    alarm_code      TEXT UNIQUE NOT NULL,
    description     TEXT NOT NULL,
    priority        INTEGER NOT NULL CHECK (priority BETWEEN 1 AND 4),
    category        TEXT NOT NULL,
    condition_type  TEXT NOT NULL, -- 'threshold', 'rate_of_change', 'deviation', 'ml_prediction'
    condition_config JSONB NOT NULL,
    response_procedure TEXT,
    auto_acknowledge BOOLEAN DEFAULT FALSE,
    shelve_max_hours INTEGER DEFAULT 24,
    is_safety_critical BOOLEAN DEFAULT FALSE,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- Maintenance records
CREATE TABLE maintenance_logs (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    asset_id        UUID NOT NULL REFERENCES assets(id),
    maintenance_type TEXT NOT NULL, -- 'preventive', 'corrective', 'predictive', 'emergency'
    scheduled_date  DATE,
    completed_date  DATE,
    technician_id   UUID REFERENCES users(id),
    work_order_num  TEXT,
    description     TEXT,
    parts_replaced  JSONB,
    downtime_hours  REAL,
    cost_usd        DECIMAL(10,2),
    ml_trigger      BOOLEAN DEFAULT FALSE, -- Was this triggered by predictive maintenance?
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- Immutable audit log
CREATE TABLE audit_trail (
    id              BIGSERIAL PRIMARY KEY,
    ts              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    actor_id        UUID,
    actor_type      TEXT NOT NULL, -- 'user', 'service', 'edge_device'
    action          TEXT NOT NULL,
    resource_type   TEXT NOT NULL,
    resource_id     TEXT,
    old_value       JSONB,
    new_value       JSONB,
    ip_address      INET,
    user_agent      TEXT,
    correlation_id  UUID
);
```

---

## 11. Dashboard Architecture

### 11.1 Dashboard Hierarchy

```mermaid
graph TD
    subgraph "Level 1 — Portfolio Overview"
        L1["Multi-Site Map View<br/>KPIs: Total MW, Revenue, Availability"]
    end

    subgraph "Level 2 — Site Overview"
        L2A["Site Single-Line Diagram"]
        L2B["Real-time Power Flow"]
        L2C["Alarm Summary"]
        L2D["Weather & Grid Status"]
    end

    subgraph "Level 3 — Subsystem Detail"
        L3A["Battery Rack Matrix<br/>(Heatmaps: V, T, SoC)"]
        L3B["PCS Performance"]
        L3C["Thermal Management"]
        L3D["Grid Interconnection"]
    end

    subgraph "Level 4 — Analytics & ML"
        L4A["SoH Trends & Forecast"]
        L4B["RUL Dashboard"]
        L4C["Anomaly Detection"]
        L4D["Energy Trading P&L"]
        L4E["Capacity Fade Analysis"]
    end

    subgraph "Level 5 — Administration"
        L5A["User Management"]
        L5B["Alarm Configuration"]
        L5C["System Health"]
        L5D["Audit Logs"]
    end

    L1 --> L2A & L2B & L2C & L2D
    L2A & L2B --> L3A & L3B & L3C & L3D
    L3A --> L4A & L4B & L4C & L4E
    L3B --> L4D
    L2C --> L5B
```

### 11.2 Dashboard Technology Stack

| Component | Technology | Justification |
|---|---|---|
| **Primary Framework** | React 18 + TypeScript | Type safety, component ecosystem, industry standard |
| **State Management** | Zustand + React Query | Lightweight, server-state caching, real-time updates |
| **Charting** | Apache ECharts + D3.js | High-performance canvas rendering for 10k+ data points |
| **Real-time** | WebSocket (native) + Server-Sent Events | Bi-directional for commands, unidirectional for telemetry |
| **Operational Panels** | Grafana (embedded via iframe) | Pre-built TimescaleDB integration, alerting |
| **Maps** | Leaflet + MapLibre GL | Site geolocation, GIS integration |
| **Tables** | TanStack Table v8 | Virtualized, sortable, filterable for alarm/event logs |
| **Design System** | Custom (CSS variables + component library) | Industry-specific controls (gauges, SLDs, heatmaps) |
| **Accessibility** | WCAG 2.1 AA compliance | Required for control room environments |

### 11.3 Key Visualization Components

| Component | Description | Data Source |
|---|---|---|
| **Battery Heatmap** | Cell-level voltage/temperature grid (color-coded) | WebSocket stream |
| **Power Flow Diagram** | Animated Sankey/SLD showing energy flow (grid ↔ battery) | WebSocket stream |
| **SoH Trajectory Chart** | Historical SoH with ML-predicted future curve and CI bands | REST API (cached) |
| **Alarm Waterfall** | Chronological alarm timeline with severity coloring (ISA-18.2) | WebSocket + REST |
| **Capacity Fade Curve** | dQ/dV and dV/dQ curves overlaid across cycles | REST API |
| **Revenue Tracker** | Cumulative revenue from arbitrage, frequency regulation, capacity | REST API |
| **Edge Node Status** | Health indicators for all edge devices (latency, CPU, buffer fill) | WebSocket |

---

## 12. API Architecture

### 12.1 API Gateway Design

```mermaid
graph LR
    subgraph "External Clients"
        WEB2["Web Dashboard"]
        MOB2["Mobile App"]
        EXT["3rd Party<br/>(Grid Operator / ISO)"]
    end

    subgraph "API Gateway (Kong / Traefik)"
        AUTH2["Auth Middleware<br/>(JWT validation)"]
        RL["Rate Limiter<br/>(100 req/s/user)"]
        CORS2["CORS Policy"]
        LOG["Request Logging"]
        ROUTE["Route Matching"]
    end

    subgraph "Backend Services"
        V1["/api/v1/telemetry"]
        V2["/api/v1/alarms"]
        V3["/api/v1/assets"]
        V4["/api/v1/predictions"]
        V5["/api/v1/dispatch"]
        V6["/api/v1/reports"]
        V7["/api/v1/admin"]
        WS2["/ws/v1/stream"]
    end

    WEB2 & MOB2 & EXT --> AUTH2 --> RL --> CORS2 --> LOG --> ROUTE
    ROUTE --> V1 & V2 & V3 & V4 & V5 & V6 & V7 & WS2
```

### 12.2 REST API Endpoints

| Method | Endpoint | Description | Auth |
|---|---|---|---|
| **Telemetry** | | | |
| GET | `/api/v1/telemetry/{site_id}/latest` | Latest readings for all racks | Operator |
| GET | `/api/v1/telemetry/{site_id}/history?start=&end=&interval=` | Historical data with aggregation | Operator |
| GET | `/api/v1/telemetry/{site_id}/racks/{rack_id}/cells` | Cell-level detail | Engineer |
| **Alarms** | | | |
| GET | `/api/v1/alarms/active` | All active alarms | Operator |
| POST | `/api/v1/alarms/{alarm_id}/acknowledge` | Acknowledge alarm | Operator |
| POST | `/api/v1/alarms/{alarm_id}/shelve` | Shelve alarm (time-limited) | Engineer |
| GET | `/api/v1/alarms/history?severity=&start=&end=` | Alarm history | Operator |
| PUT | `/api/v1/alarms/definitions/{id}` | Update alarm definition | Administrator |
| **Assets** | | | |
| GET | `/api/v1/assets` | List all assets (filterable) | Operator |
| GET | `/api/v1/assets/{id}` | Asset detail | Operator |
| POST | `/api/v1/assets` | Register new asset | Administrator |
| GET | `/api/v1/assets/{id}/maintenance` | Maintenance history | Engineer |
| POST | `/api/v1/assets/{id}/maintenance` | Log maintenance event | Engineer |
| **Predictions** | | | |
| GET | `/api/v1/predictions/soh/{rack_id}` | SoH forecast | Engineer |
| GET | `/api/v1/predictions/rul/{rack_id}` | Remaining useful life | Engineer |
| GET | `/api/v1/predictions/anomalies?active=true` | Current anomalies | Operator |
| GET | `/api/v1/predictions/capacity-fade/{rack_id}` | Capacity degradation curve | Engineer |
| **Dispatch** | | | |
| GET | `/api/v1/dispatch/schedule` | Current dispatch schedule | Operator |
| POST | `/api/v1/dispatch/override` | Manual dispatch override | Engineer |
| GET | `/api/v1/dispatch/revenue?period=` | Revenue analytics | Engineer |
| **Reports** | | | |
| POST | `/api/v1/reports/generate` | Generate report (async) | Engineer |
| GET | `/api/v1/reports/{id}/download` | Download generated report | Operator |
| GET | `/api/v1/reports/templates` | List report templates | Operator |
| **Admin** | | | |
| GET | `/api/v1/admin/users` | List users | Administrator |
| POST | `/api/v1/admin/users` | Create user | Administrator |
| GET | `/api/v1/admin/audit-log` | Query audit trail | Auditor |
| GET | `/api/v1/admin/system/health` | System health check | Administrator |

### 12.3 WebSocket API

```
Connection: wss://api.bess.example.com/ws/v1/stream
Auth: Bearer token in query param or first message

Subscribe Message:
{
  "action": "subscribe",
  "channels": [
    "telemetry.SITE-001.RACK-01",
    "alarms.active",
    "predictions.anomalies"
  ]
}

Data Push:
{
  "channel": "telemetry.SITE-001.RACK-01",
  "ts": "2026-07-13T04:27:44.123Z",
  "data": { ... }
}

Command (Engineer+):
{
  "action": "command",
  "target": "PCS-001",
  "command": "set_active_power",
  "params": { "power_kw": 500.0 },
  "correlation_id": "uuid-here"
}
```

### 12.4 gRPC Services (Internal)

```protobuf
// Inter-service communication (not exposed externally)
service TelemetryService {
  rpc GetLatest(SiteRequest) returns (TelemetrySnapshot);
  rpc StreamTelemetry(SiteRequest) returns (stream TelemetryEvent);
}

service PredictionService {
  rpc PredictSoH(SoHRequest) returns (SoHPrediction);
  rpc PredictRUL(RULRequest) returns (RULPrediction);
  rpc DetectAnomalies(AnomalyRequest) returns (AnomalyResult);
}

service DispatchService {
  rpc GetSchedule(ScheduleRequest) returns (DispatchSchedule);
  rpc OptimizeDispatch(OptimizationRequest) returns (DispatchSchedule);
}
```

---

## 13. Folder Structure

```
bess-ems/
├── README.md
├── LICENSE
├── docker-compose.yml                    # Local development stack
├── docker-compose.prod.yml               # Production overrides
├── Makefile                              # Build/deploy commands
├── .env.example                          # Environment template
├── .github/
│   ├── workflows/
│   │   ├── ci.yml                        # Lint, test, build
│   │   ├── cd-staging.yml                # Deploy to staging
│   │   ├── cd-production.yml             # Deploy to production
│   │   └── security-scan.yml             # SAST + dependency audit
│   └── CODEOWNERS
│
├── docs/
│   ├── architecture/
│   │   ├── system-architecture.md
│   │   ├── data-flow.md
│   │   ├── network-topology.md
│   │   └── diagrams/                     # Draw.io / Mermaid sources
│   ├── api/
│   │   ├── openapi-spec.yaml             # OpenAPI 3.1 specification
│   │   └── grpc-docs/
│   ├── protocols/
│   │   ├── modbus-register-map.yaml
│   │   ├── mqtt-topic-spec.md
│   │   └── opcua-information-model.xml
│   ├── security/
│   │   ├── threat-model.md
│   │   ├── certificate-architecture.md
│   │   └── incident-response-plan.md
│   ├── operations/
│   │   ├── runbook.md
│   │   ├── deployment-guide.md
│   │   └── disaster-recovery.md
│   └── research/
│       ├── literature-review.md
│       ├── battery-degradation-models.md
│       └── benchmark-results.md
│
├── edge/
│   ├── gateway/                          # Edge Gateway Application
│   │   ├── Cargo.toml                    # Rust project
│   │   ├── src/
│   │   │   ├── main.rs
│   │   │   ├── config.rs
│   │   │   ├── protocols/
│   │   │   │   ├── mod.rs
│   │   │   │   ├── modbus_client.rs
│   │   │   │   ├── can_adapter.rs
│   │   │   │   └── opcua_server.rs
│   │   │   ├── pipeline/
│   │   │   │   ├── mod.rs
│   │   │   │   ├── normalizer.rs
│   │   │   │   ├── quality_checker.rs
│   │   │   │   └── aggregator.rs
│   │   │   ├── buffer/
│   │   │   │   ├── mod.rs
│   │   │   │   ├── store_forward.rs
│   │   │   │   └── priority_queue.rs
│   │   │   ├── mqtt/
│   │   │   │   ├── mod.rs
│   │   │   │   ├── publisher.rs
│   │   │   │   └── subscriber.rs
│   │   │   └── safety/
│   │   │       ├── mod.rs
│   │   │       ├── interlock_logic.rs
│   │   │       └── watchdog.rs
│   │   └── tests/
│   │       ├── integration/
│   │       └── unit/
│   │
│   ├── analytics/                        # Edge Analytics Engine
│   │   ├── pyproject.toml
│   │   ├── src/
│   │   │   ├── __init__.py
│   │   │   ├── inference_engine.py
│   │   │   ├── feature_extractor.py
│   │   │   ├── models/
│   │   │   │   ├── anomaly_detector.onnx
│   │   │   │   ├── soc_estimator.onnx
│   │   │   │   └── thermal_predictor.onnx
│   │   │   └── config/
│   │   │       └── edge_models.yaml
│   │   └── tests/
│   │
│   ├── hmi/                              # Local HMI (Lightweight Web UI)
│   │   ├── package.json
│   │   ├── src/
│   │   │   ├── App.tsx
│   │   │   ├── pages/
│   │   │   │   ├── Overview.tsx
│   │   │   │   ├── Alarms.tsx
│   │   │   │   └── Diagnostics.tsx
│   │   │   └── components/
│   │   └── vite.config.ts
│   │
│   ├── config/
│   │   ├── edge-config.yaml              # Master edge configuration
│   │   ├── modbus-device-profiles/       # Per-device register maps
│   │   │   ├── catl-bms-280ah.yaml
│   │   │   └── sungrow-pcs-st2752ux.yaml
│   │   └── network/
│   │       ├── firewall-rules.nft
│   │       └── wireguard.conf
│   │
│   └── deployment/
│       ├── Dockerfile.gateway
│       ├── Dockerfile.analytics
│       ├── docker-compose.edge.yml
│       └── ansible/
│           ├── playbook-provision.yml
│           └── playbook-harden.yml
│
├── cloud/
│   ├── services/
│   │   ├── svc-gateway/                  # API Gateway (Go)
│   │   │   ├── go.mod
│   │   │   ├── cmd/server/main.go
│   │   │   ├── internal/
│   │   │   │   ├── middleware/
│   │   │   │   ├── routes/
│   │   │   │   └── handlers/
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-telemetry-ingestion/      # Ingestion Service (Rust)
│   │   │   ├── Cargo.toml
│   │   │   ├── src/
│   │   │   │   ├── main.rs
│   │   │   │   ├── kafka_consumer.rs
│   │   │   │   ├── tsdb_writer.rs
│   │   │   │   └── schema_validator.rs
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-ems-core/                 # EMS Core Engine (Python)
│   │   │   ├── pyproject.toml
│   │   │   ├── src/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── domain/
│   │   │   │   │   ├── battery_model.py
│   │   │   │   │   ├── soc_calculator.py
│   │   │   │   │   ├── soh_tracker.py
│   │   │   │   │   └── dispatch_engine.py
│   │   │   │   ├── application/
│   │   │   │   │   ├── use_cases/
│   │   │   │   │   └── services/
│   │   │   │   ├── infrastructure/
│   │   │   │   │   ├── db/
│   │   │   │   │   ├── messaging/
│   │   │   │   │   └── external/
│   │   │   │   └── api/
│   │   │   │       ├── rest/
│   │   │   │       └── grpc/
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-predictive-maintenance/   # ML Serving (Python)
│   │   │   ├── pyproject.toml
│   │   │   ├── src/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── model_server.py
│   │   │   │   ├── feature_pipeline.py
│   │   │   │   ├── models/
│   │   │   │   │   ├── soh_predictor.py
│   │   │   │   │   ├── rul_forecaster.py
│   │   │   │   │   ├── anomaly_detector.py
│   │   │   │   │   └── capacity_fade.py
│   │   │   │   └── serving/
│   │   │   │       ├── triton_config.py
│   │   │   │       └── ab_testing.py
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-alarm-engine/             # Alarm Management (Go)
│   │   │   ├── go.mod
│   │   │   ├── cmd/server/main.go
│   │   │   ├── internal/
│   │   │   │   ├── rules/
│   │   │   │   ├── state_machine/
│   │   │   │   └── notification/
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-energy-optimizer/         # Optimization (Python)
│   │   │   ├── pyproject.toml
│   │   │   ├── src/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── price_forecaster.py
│   │   │   │   ├── arbitrage_engine.py
│   │   │   │   ├── frequency_regulation.py
│   │   │   │   ├── degradation_cost.py
│   │   │   │   └── rl_dispatch/
│   │   │   │       ├── environment.py
│   │   │   │       ├── agent.py
│   │   │   │       └── reward.py
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-digital-twin/             # Digital Twin (Python/Julia)
│   │   │   ├── pyproject.toml
│   │   │   ├── src/
│   │   │   │   ├── __init__.py
│   │   │   │   ├── electrochemical_model.py  # P2D / SPM model
│   │   │   │   ├── thermal_model.py
│   │   │   │   ├── aging_model.py
│   │   │   │   ├── simulation_engine.py
│   │   │   │   └── calibration.py
│   │   │   ├── julia/                    # High-perf simulation
│   │   │   │   ├── Project.toml
│   │   │   │   └── src/
│   │   │   ├── Dockerfile
│   │   │   └── tests/
│   │   │
│   │   ├── svc-reporting/                # Reports (Python)
│   │   ├── svc-asset-management/         # Asset CRUD (Python)
│   │   ├── svc-auth/                     # Auth/RBAC (Go)
│   │   ├── svc-audit-log/                # Audit Trail (Go)
│   │   ├── svc-notification/             # Notifications (Python)
│   │   └── svc-config-manager/           # Config Mgmt (Go)
│   │
│   ├── ml/
│   │   ├── training/
│   │   │   ├── notebooks/                # Jupyter notebooks (exploration)
│   │   │   │   ├── 01_eda_battery_data.ipynb
│   │   │   │   ├── 02_feature_engineering.ipynb
│   │   │   │   ├── 03_soh_model_training.ipynb
│   │   │   │   ├── 04_rul_model_training.ipynb
│   │   │   │   ├── 05_anomaly_detection.ipynb
│   │   │   │   └── 06_rl_dispatch_training.ipynb
│   │   │   ├── pipelines/                # Production training pipelines
│   │   │   │   ├── train_soh.py
│   │   │   │   ├── train_rul.py
│   │   │   │   ├── train_anomaly.py
│   │   │   │   ├── train_dispatch_rl.py
│   │   │   │   └── train_price_forecast.py
│   │   │   ├── configs/
│   │   │   │   └── hyperparams.yaml
│   │   │   └── datasets/
│   │   │       ├── README.md             # Data sources & download instructions
│   │   │       └── preprocessing/
│   │   │
│   │   ├── feature_store/
│   │   │   ├── feature_definitions/
│   │   │   │   ├── cell_features.py
│   │   │   │   ├── module_features.py
│   │   │   │   └── system_features.py
│   │   │   └── feast_config.yaml
│   │   │
│   │   └── evaluation/
│   │       ├── benchmarks/
│   │       └── model_comparison.py
│   │
│   └── stream-processing/
│       ├── flink-jobs/                   # Apache Flink (or Benthos)
│       │   ├── telemetry-normalizer/
│       │   ├── feature-windower/
│       │   └── alarm-correlator/
│       └── configs/
│
├── dashboard/
│   ├── package.json
│   ├── tsconfig.json
│   ├── vite.config.ts
│   ├── src/
│   │   ├── main.tsx
│   │   ├── App.tsx
│   │   ├── routes/
│   │   │   ├── index.tsx
│   │   │   ├── site-overview.tsx
│   │   │   ├── battery-detail.tsx
│   │   │   ├── alarms.tsx
│   │   │   ├── predictions.tsx
│   │   │   ├── dispatch.tsx
│   │   │   ├── reports.tsx
│   │   │   └── admin/
│   │   ├── components/
│   │   │   ├── ui/                       # Base design system
│   │   │   ├── charts/
│   │   │   │   ├── BatteryHeatmap.tsx
│   │   │   │   ├── PowerFlowDiagram.tsx
│   │   │   │   ├── SoHTrendChart.tsx
│   │   │   │   ├── AlarmTimeline.tsx
│   │   │   │   └── CapacityFadeCurve.tsx
│   │   │   ├── dashboards/
│   │   │   ├── forms/
│   │   │   └── layout/
│   │   ├── hooks/
│   │   │   ├── useWebSocket.ts
│   │   │   ├── useTelemetry.ts
│   │   │   └── useAlarms.ts
│   │   ├── stores/
│   │   │   ├── telemetryStore.ts
│   │   │   └── alarmStore.ts
│   │   ├── services/
│   │   │   ├── api.ts
│   │   │   └── websocket.ts
│   │   ├── types/
│   │   │   ├── telemetry.ts
│   │   │   ├── alarm.ts
│   │   │   └── asset.ts
│   │   └── styles/
│   │       ├── index.css
│   │       ├── variables.css
│   │       └── components/
│   └── tests/
│
├── simulators/                           # Hardware simulators for development
│   ├── bms-simulator/                    # Simulates BMS Modbus TCP server
│   │   ├── pyproject.toml
│   │   ├── src/
│   │   │   ├── bms_sim.py
│   │   │   ├── cell_model.py
│   │   │   └── register_map.py
│   │   └── profiles/
│   │       ├── normal_cycling.yaml
│   │       ├── thermal_event.yaml
│   │       └── degradation_accelerated.yaml
│   │
│   ├── pcs-simulator/                    # Simulates PCS/Inverter
│   ├── grid-simulator/                   # Simulates grid conditions
│   └── load-generator/                   # Stress testing
│
├── infrastructure/
│   ├── kubernetes/
│   │   ├── base/
│   │   │   ├── namespaces.yaml
│   │   │   ├── resource-quotas.yaml
│   │   │   └── network-policies.yaml
│   │   ├── apps/
│   │   │   ├── kafka/
│   │   │   ├── timescaledb/
│   │   │   ├── postgresql/
│   │   │   ├── redis/
│   │   │   ├── grafana/
│   │   │   ├── prometheus/
│   │   │   ├── keycloak/
│   │   │   └── vault/
│   │   ├── services/                     # Deployments for each svc-*
│   │   └── overlays/
│   │       ├── development/
│   │       ├── staging/
│   │       └── production/
│   │
│   ├── terraform/                        # Cloud provisioning
│   │   ├── modules/
│   │   ├── environments/
│   │   └── backend.tf
│   │
│   └── monitoring/
│       ├── grafana-dashboards/
│       │   ├── bess-overview.json
│       │   ├── kafka-metrics.json
│       │   └── ml-model-performance.json
│       ├── prometheus-rules/
│       │   ├── bess-alerts.yaml
│       │   └── infra-alerts.yaml
│       └── loki-config.yaml
│
├── security/
│   ├── pki/
│   │   ├── ca-config.json
│   │   ├── generate-certs.sh
│   │   └── vault-pki-setup.sh
│   ├── policies/
│   │   ├── keycloak-realm-export.json
│   │   ├── opa-policies/                 # Open Policy Agent
│   │   └── network-policies/
│   └── scanning/
│       ├── trivy-config.yaml
│       └── sonarqube-config.yaml
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── e2e/
│   ├── performance/
│   │   ├── locust/
│   │   │   ├── locustfile.py
│   │   │   └── scenarios/
│   │   └── k6/
│   └── security/
│       └── zap-scan-config.yaml
│
├── proto/                                # Shared Protobuf definitions
│   ├── telemetry.proto
│   ├── prediction.proto
│   ├── alarm.proto
│   ├── dispatch.proto
│   └── common.proto
│
└── shared/
    ├── schemas/
    │   ├── avro/                          # Kafka message schemas
    │   │   ├── telemetry-raw.avsc
    │   │   ├── telemetry-normalized.avsc
    │   │   └── alarm-event.avsc
    │   └── json-schema/                   # API validation schemas
    ├── constants/
    │   ├── alarm_codes.py
    │   └── unit_conversions.py
    └── utils/
```

---

## 14. Technology Stack

### 14.1 Core Technologies

| Category | Technology | Version | Justification |
|---|---|---|---|
| **Edge Gateway** | **Rust** | 1.80+ | Zero-cost abstractions, memory safety without GC (critical for real-time), async I/O (tokio), excellent Modbus/CAN libraries |
| **Edge Analytics** | **Python + ONNX Runtime** | 3.12+ | ONNX for cross-framework model portability, Python for rapid model iteration |
| **Cloud Services (Performance)** | **Go** | 1.23+ | Low-latency, small binary size, excellent concurrency (goroutines), ideal for API gateway and alarm engine |
| **Cloud Services (ML/Domain)** | **Python (FastAPI)** | 3.12+ | ML ecosystem (PyTorch, scikit-learn), domain modeling, async support |
| **Ingestion Pipeline** | **Rust** | 1.80+ | Maximum throughput for Kafka → TSDB path, no GC pauses |
| **Frontend** | **React 18 + TypeScript** | 18.3+ | Industry standard, strong typing, rich ecosystem |
| **Mobile** | **Flutter** | 3.24+ | Cross-platform (iOS/Android), industrial HMI patterns |

### 14.2 Data & Messaging

| Category | Technology | Justification |
|---|---|---|
| **Message Broker (Edge)** | Mosquitto 2.x | Lightweight MQTT 5.0, runs on constrained edge hardware |
| **Message Broker (Cloud)** | Apache Kafka (KRaft) | High-throughput, durable, exactly-once semantics, topic partitioning |
| **Schema Registry** | Confluent Schema Registry | Avro schema evolution, backward/forward compatibility |
| **Stream Processing** | Apache Flink or Benthos | Flink for complex windowing; Benthos for simpler transformations |
| **Time-Series DB** | TimescaleDB 2.x | PostgreSQL-compatible (SQL), hypertables, continuous aggregates, compression (10:1), data tiering |
| **Relational DB** | PostgreSQL 16 | ACID, JSONB, row-level security, battle-tested |
| **Cache** | Redis 7.x (Cluster) | Sub-ms latency, Pub/Sub for real-time state broadcast |
| **Object Storage** | MinIO (self-hosted) or S3 | ML model artifacts, reports, cold data archival |
| **Feature Store** | Feast | Versioned feature management, online/offline serving |

### 14.3 ML/AI

| Category | Technology | Justification |
|---|---|---|
| **Training Framework** | PyTorch 2.x | Dynamic graphs, TFT and RL support, ONNX export |
| **Gradient Boosting** | XGBoost / LightGBM | Tabular data (SoH, classification), fast inference |
| **Edge Inference** | ONNX Runtime (C++ backend) | Cross-platform, hardware acceleration (TensorRT on Jetson) |
| **Cloud Inference** | NVIDIA Triton / TorchServe | Multi-model serving, dynamic batching, A/B testing |
| **Experiment Tracking** | MLflow | Model versioning, metrics logging, artifact storage |
| **Workflow Orchestration** | Argo Workflows | Kubernetes-native training pipeline orchestration |
| **Model Monitoring** | Evidently AI | Data drift detection, prediction quality monitoring |
| **RL Framework** | Stable-Baselines3 (SAC) | Proven algorithms for continuous action spaces |

### 14.4 Infrastructure & DevOps

| Category | Technology | Justification |
|---|---|---|
| **Container Runtime** | Docker / Podman | Standard containerization; Podman for rootless on edge |
| **Orchestration** | Kubernetes (k3s for edge) | Production-grade workload management |
| **Service Mesh** | Linkerd | Lightweight mTLS, observability (vs. Istio overhead) |
| **CI/CD** | GitHub Actions + ArgoCD | GitOps deployment, declarative infrastructure |
| **IaC** | Terraform + Ansible | Terraform for cloud resources; Ansible for edge provisioning |
| **Monitoring** | Prometheus + Grafana | Industry standard, native k8s integration |
| **Logging** | Loki + Promtail | Log aggregation, label-based queries, cost-effective |
| **Tracing** | Tempo (OpenTelemetry) | Distributed tracing across microservices |
| **Secrets** | HashiCorp Vault | Dynamic secrets, PKI, transit encryption |
| **Auth** | Keycloak | OAuth 2.0 / OIDC, RBAC, MFA, LDAP federation |

### 14.5 Security

| Category | Technology | Justification |
|---|---|---|
| **SIEM** | Wazuh | Open-source, OT-aware, HIDS + log analysis |
| **IDS** | Suricata | Network-based intrusion detection, OT rule sets |
| **Vulnerability Scanning** | Trivy + Grype | Container image scanning, SBOM generation |
| **SAST** | SonarQube + Semgrep | Static code analysis, security pattern detection |
| **DAST** | OWASP ZAP | API security testing |
| **Policy Engine** | Open Policy Agent (OPA) | Declarative authorization policies, Kubernetes admission |

---

## 15. Module Breakdown (38 Modules)

### Tier 0 — Field Interface Modules

| # | Module | Responsibility |
|---|---|---|
| M01 | **Modbus TCP Client** | Poll BMS/PCS/meter registers, connection pooling, retry logic, register map abstraction |
| M02 | **CAN Bus Adapter** | CAN 2.0B frame parsing, DBC file support, raw cell data acquisition |
| M03 | **OPC UA Server** | Expose unified information model, Pub/Sub + Client/Server modes, security policies |
| M04 | **DNP3 Gateway** | Grid protection relay communication, IEEE 1815 compliance |
| M05 | **Device Profile Manager** | YAML-based device configuration, register maps, scaling factors, unit conversion rules |

### Tier 1 — Edge Computing Modules

| # | Module | Responsibility |
|---|---|---|
| M06 | **Protocol Normalizer** | Convert heterogeneous protocol data into unified telemetry schema (Protobuf) |
| M07 | **Data Quality Engine** | Timestamp alignment, outlier rejection, gap filling, quality flag generation |
| M08 | **Edge Feature Engine** | Sliding window computation (5s–5min), statistical features, rate-of-change |
| M09 | **Edge Inference Engine** | ONNX Runtime model loading, batch inference, model hot-swap |
| M10 | **Safety Interlock Logic** | Deterministic threshold checks, emergency disconnect commands, watchdog timer |
| M11 | **Store-and-Forward Buffer** | SQLite WAL buffer, priority queuing, LZ4 compression, replay with dedup |
| M12 | **MQTT Publisher** | QoS management, topic routing, TLS 1.3, last-will-and-testament |
| M13 | **Edge Configuration Agent** | Remote config updates (MQTT commands), rollback, feature flags |
| M14 | **Local HMI Server** | Lightweight React dashboard for on-site operators, no cloud dependency |

### Tier 2 — Communication & Security Modules

| # | Module | Responsibility |
|---|---|---|
| M15 | **MQTT Broker Manager** | EMQX/HiveMQ cluster management, ACL rules, client certificate auth |
| M16 | **Kafka Bridge** | MQTT → Kafka topic routing, schema serialization (Avro), guaranteed delivery |
| M17 | **VPN/Tunnel Manager** | WireGuard tunnel lifecycle, automatic reconnection, key rotation |
| M18 | **Certificate Manager** | Vault PKI integration, auto-renewal, certificate distribution to edge nodes |

### Tier 3 — Cloud Application Modules

| # | Module | Responsibility |
|---|---|---|
| M19 | **Telemetry Ingestion Pipeline** | Kafka consumer, schema validation, TimescaleDB batch writer |
| M20 | **Stream Processing Engine** | Flink/Benthos jobs: normalization, windowed aggregation, alarm correlation |
| M21 | **EMS Core Engine** | SoC/SoH computation (Coulomb counting + EKF), system state management |
| M22 | **Alarm Management Engine** | ISA-18.2 compliant state machine (ACTIVE→ACK→CLEAR), priority-based routing |
| M23 | **Predictive Maintenance Service** | SoH prediction, RUL forecasting, anomaly detection, maintenance scheduling |
| M24 | **Energy Optimization Service** | Price forecasting, arbitrage optimization, frequency regulation dispatch |
| M25 | **Dispatch Scheduler** | RL-based optimal charge/discharge scheduling, degradation-aware |
| M26 | **Digital Twin Service** | SPM/P2D electrochemical model, thermal simulation, what-if analysis |
| M27 | **Reporting Engine** | Automated report generation (PDF/CSV), compliance reporting, scheduling |
| M28 | **Asset Management Service** | Equipment CRUD, warranty tracking, firmware version management |
| M29 | **Notification Service** | Multi-channel dispatch (email, SMS, PagerDuty, Teams), escalation policies |

### Tier 3 — ML Platform Modules

| # | Module | Responsibility |
|---|---|---|
| M30 | **Feature Store** | Feast-based feature management, online/offline serving, feature versioning |
| M31 | **Training Pipeline** | Argo Workflows orchestration, hyperparameter tuning, cross-validation |
| M32 | **Model Registry** | MLflow model versioning, stage management (staging → production), A/B routing |
| M33 | **Model Monitoring** | Drift detection (Evidently), prediction quality tracking, retraining triggers |

### Tier 3 — Infrastructure Modules

| # | Module | Responsibility |
|---|---|---|
| M34 | **API Gateway** | REST routing, JWT validation, rate limiting, request logging, CORS |
| M35 | **Auth & RBAC Service** | Keycloak integration, ABAC policies, session management, MFA |
| M36 | **Audit Trail Service** | Immutable append-only log, compliance queries, WORM support |

### Tier 4 — Presentation Modules

| # | Module | Responsibility |
|---|---|---|
| M37 | **Operator Dashboard** | React SPA: real-time telemetry visualization, alarm management, dispatch control |
| M38 | **Grafana Operational Panels** | Pre-built TimescaleDB dashboards, alerting integration, embedded in main UI |

---

## 16. Development Roadmap

### Phase 0 — Foundation & Research (Weeks 1–3)

| Milestone | Deliverables |
|---|---|
| **M0.1** Architecture finalization | This document, reviewed and approved |
| **M0.2** Research & literature review | Battery degradation models, IEC 62443 gap analysis, protocol specifications |
| **M0.3** Development environment setup | Docker Compose stack, CI/CD pipeline, repository structure |
| **M0.4** Hardware procurement | Edge node, Modbus TCP simulator hardware (or software simulators) |

### Phase 1 — Edge Data Acquisition (Weeks 4–7)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M1.1** BMS/PCS simulators operational | Modbus TCP server simulating realistic battery data | Simulators |
| **M1.2** Edge gateway MVP | Modbus polling, data normalization, MQTT publishing | M01, M05, M06, M12 |
| **M1.3** Store-and-forward operational | SQLite buffer, priority queue, offline resilience | M11 |
| **M1.4** OPC UA server | Information model exposed, client browsable | M03 |
| **M1.5** Data quality engine | Outlier rejection, gap filling, quality flags | M07 |

### Phase 2 — Cloud Ingestion & Storage (Weeks 8–11)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M2.1** Kafka cluster deployed | 3-broker KRaft, schema registry, topics created | M16 |
| **M2.2** Ingestion pipeline operational | MQTT → Kafka → TimescaleDB end-to-end | M19 |
| **M2.3** Database schema deployed | Hypertables, continuous aggregates, retention policies | M19 |
| **M2.4** Stream processing jobs | Normalization, 1-min/1-hr aggregation | M20 |
| **M2.5** PostgreSQL app database | Asset, user, alarm definition tables | M28, M36 |

### Phase 3 — Core EMS & Alarms (Weeks 12–15)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M3.1** EMS core engine | SoC calculation (Coulomb counting + EKF), SoH tracking | M21 |
| **M3.2** Alarm engine MVP | Threshold-based alarms, ISA-18.2 state machine | M22 |
| **M3.3** Notification service | Email + webhook notifications for alarms | M29 |
| **M3.4** API gateway + auth | REST API with JWT auth, RBAC, rate limiting | M34, M35 |
| **M3.5** Audit trail | Immutable logging for all state-changing operations | M36 |

### Phase 4 — Dashboard & Visualization (Weeks 16–19)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M4.1** Dashboard scaffold | React app, routing, design system, auth integration | M37 |
| **M4.2** Real-time telemetry views | Battery heatmap, power flow diagram, live SoC/SoH | M37 |
| **M4.3** Alarm management UI | Active alarms, acknowledgment, history, filtering | M37 |
| **M4.4** Grafana panels | Operational dashboards embedded in main UI | M38 |
| **M4.5** WebSocket integration | Real-time data push to dashboard | M34, M37 |

### Phase 5 — AI/ML Pipeline (Weeks 20–25)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M5.1** Feature engineering pipeline | Feature definitions, Feast store, offline features | M30, M08 |
| **M5.2** SoH prediction model | XGBoost model trained, validated, registered in MLflow | M23, M31, M32 |
| **M5.3** RUL forecasting model | TFT model with uncertainty quantification | M23, M31 |
| **M5.4** Anomaly detection | Isolation Forest + Autoencoder ensemble | M23, M31 |
| **M5.5** Edge model deployment | ONNX export, edge inference engine operational | M09 |
| **M5.6** Model monitoring | Drift detection, retraining pipeline | M33 |
| **M5.7** Predictive maintenance dashboard | SoH trends, RUL forecasts, anomaly alerts in UI | M37 |

### Phase 6 — Advanced Features (Weeks 26–30)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M6.1** Energy price forecaster | LightGBM model, 24h-ahead price predictions | M24 |
| **M6.2** Optimal dispatch (RL) | SAC agent trained in simulation, deployed | M25 |
| **M6.3** Digital twin MVP | SPM battery model, thermal simulation | M26 |
| **M6.4** Reporting engine | Automated daily/monthly reports, compliance templates | M27 |
| **M6.5** Edge safety interlock | Deterministic safety logic, hardware watchdog | M10 |

### Phase 7 — Security Hardening & Testing (Weeks 31–34)

| Milestone | Deliverables | Modules |
|---|---|---|
| **M7.1** PKI infrastructure | Vault CA, automated certificate issuance, rotation | M18 |
| **M7.2** Network segmentation | VLAN configuration, firewall rules, DMZ setup | M17 |
| **M7.3** Security scanning | SAST, DAST, container scanning, penetration testing | Security |
| **M7.4** Integration testing | End-to-end test suite, failure scenario testing | Tests |
| **M7.5** Performance testing | Load testing (Locust/k6), latency benchmarks | Tests |
| **M7.6** CIS hardening | Edge node OS hardening, compliance audit | M13 |

### Phase 8 — Documentation & Deployment (Weeks 35–38)

| Milestone | Deliverables |
|---|---|
| **M8.1** Kubernetes manifests | Production-ready k8s configs with Kustomize overlays |
| **M8.2** Operational runbook | Deployment procedures, troubleshooting, disaster recovery |
| **M8.3** API documentation | OpenAPI spec, Postman collection, developer guide |
| **M8.4** Research paper draft | System design, experimental results, benchmarks |
| **M8.5** Final demo | End-to-end demonstration with simulated BESS site |

---

## 17. Module Interaction Map

```mermaid
graph TB
    subgraph "Field → Edge"
        M01["M01: Modbus Client"] -->|raw registers| M06["M06: Normalizer"]
        M02["M02: CAN Adapter"] -->|raw frames| M06
        M05["M05: Device Profiles"] -.->|config| M01 & M02
        M06 -->|unified schema| M07["M07: Quality Engine"]
        M07 -->|clean data| M08["M08: Feature Engine"]
        M07 -->|clean data| M10["M10: Safety Interlock"]
        M08 -->|features| M09["M09: Edge Inference"]
        M09 -->|anomaly alerts| M10
        M09 -->|predictions| M12["M12: MQTT Publisher"]
        M10 -->|safety commands| M01
        M07 -->|telemetry| M11["M11: Store & Forward"]
        M11 -->|buffered data| M12
        M12 -->|MQTT| M15["M15: MQTT Broker"]
        M03["M03: OPC UA Server"] -->|subscription| M15
        M13["M13: Config Agent"] -.->|config updates| M01 & M06 & M09
    end

    subgraph "Edge → Cloud"
        M15 -->|bridge| M16["M16: Kafka Bridge"]
        M17["M17: VPN Manager"] -.->|secure tunnel| M15
        M18["M18: Cert Manager"] -.->|certificates| M12 & M15 & M17
    end

    subgraph "Cloud Processing"
        M16 -->|Kafka topics| M19["M19: Ingestion"]
        M16 -->|Kafka topics| M20["M20: Stream Processing"]
        M19 -->|write| TSDB["TimescaleDB"]
        M20 -->|aggregates| TSDB
        M20 -->|features| M30["M30: Feature Store"]
        M30 -->|training data| M31["M31: Training Pipeline"]
        M31 -->|models| M32["M32: Model Registry"]
        M32 -->|serving models| M23["M23: Predictive Maint."]
        M33["M33: Model Monitor"] -->|drift alert| M31
        M23 -->|predictions| TSDB
    end

    subgraph "Cloud Applications"
        M21["M21: EMS Core"] -->|SoC/SoH| TSDB
        M21 -->|state| M22["M22: Alarm Engine"]
        M23 -->|anomaly| M22
        M22 -->|alarm events| M29["M29: Notifications"]
        M24["M24: Energy Optimizer"] -->|schedule| M25["M25: Dispatch"]
        M26["M26: Digital Twin"] -->|simulation| M24
        M25 -->|commands| M16
        M28["M28: Asset Mgmt"] -->|maintenance| M23
        M27["M27: Reporting"] -->|queries| TSDB
        M36["M36: Audit Trail"] -.->|logs| ALL["All Services"]
    end

    subgraph "Presentation"
        M34["M34: API Gateway"] --> M37["M37: Dashboard"]
        M35["M35: Auth Service"] -.->|tokens| M34
        M34 --> M38["M38: Grafana Panels"]
        M14["M14: Local HMI"] -->|edge-only| M06
    end

    TSDB --> M34
    M21 & M22 & M23 & M24 & M25 & M26 & M27 & M28 --> M34
```

### Key Interaction Patterns

| Pattern | Modules Involved | Mechanism |
|---|---|---|
| **Telemetry Ingestion** | M01 → M06 → M07 → M11 → M12 → M15 → M16 → M19 → TSDB | Pipeline (ZeroMQ → MQTT → Kafka → SQL) |
| **Edge Safety Loop** | M01 → M06 → M10 → M01 (contactor) | Direct IPC, < 10ms total |
| **Edge ML Inference** | M08 → M09 → M12 | ZeroMQ IPC, ONNX Runtime |
| **Cloud Prediction** | TSDB → M30 → M23 → TSDB | gRPC, batch processing |
| **Alarm Flow** | M21/M23 → M22 → M29 → M37 | Kafka event → WebSocket push |
| **Dispatch Command** | M24 → M25 → M16 → M15 → M12 → M01 (PCS) | Kafka → MQTT → Modbus write |
| **Model Update** | M31 → M32 → M09 (edge deploy via M13) | MLflow → ONNX → OTA |
| **Config Update** | M37 → M34 → M13 → M01/M06/M09 | REST → MQTT command topic |

---

## 18. Future Enhancements

### Near-Term (6–12 months post-MVP)

| Enhancement | Description | Value |
|---|---|---|
| **Vehicle-to-Grid (V2G) Integration** | Aggregate EV batteries as virtual BESS, OpenADR 2.0 interface | Revenue stream expansion |
| **Multi-Site Fleet Management** | Centralized management of 10+ BESS sites, fleet-level optimization | Scalability for utility operators |
| **Advanced Digital Twin** | Full P2D electrochemical model (PyBaMM), 3D thermal FEM simulation | Research publication potential |
| **Blockchain Audit Trail** | Immutable energy trading records on Hyperledger Fabric | Regulatory compliance for ISO markets |
| **AR/VR Maintenance Support** | Augmented reality overlay for on-site maintenance guidance | Reduced MTTR, remote expert assistance |

### Medium-Term (12–24 months)

| Enhancement | Description | Value |
|---|---|---|
| **Federated Learning** | Train ML models across multiple sites without centralizing raw data | Privacy-preserving, multi-operator collaboration |
| **Digital Substation Integration** | IEC 61850 (GOOSE/MMS) for protection relay and switchgear control | Deeper grid integration |
| **Autonomous Energy Trading** | RL agent for automated spot market and ancillary services bidding | Revenue optimization |
| **Second-Life Battery Management** | Repurposed EV battery integration, heterogeneous cell management | Circular economy |
| **Edge AI Chip Migration** | Deploy models on Hailo-8 or Google Coral for lower power/cost | Reduced edge hardware cost |
| **GraphQL API Layer** | Flexible data querying for advanced analytics consumers | Developer experience |
| **OPC UA Companion Spec for BESS** | Contribute to OPC UA IEC 62933 companion specification | Industry standardization |

### Long-Term (24+ months)

| Enhancement | Description | Value |
|---|---|---|
| **Digital Energy Twin City** | Model BESS within city-scale energy digital twin | Urban energy planning |
| **Quantum-Safe Cryptography** | Post-quantum TLS and certificate migration (CRYSTALS-Kyber) | Future-proof security |
| **Autonomous BESS Operation** | Fully autonomous charge/discharge without human intervention (Level 4) | Operational cost reduction |
| **Generative AI Operations Copilot** | LLM-powered operator assistant for diagnostics and decision support | Reduced operator cognitive load |
| **Hardware-in-the-Loop (HIL) Testing** | Real-time simulation with actual BMS/PCS firmware for validation | Pre-deployment safety assurance |

---

## User Review Required

> [!IMPORTANT]
> **Scope Decision**: This architecture is designed for a production-grade, utility-scale system. For a final-year project with limited time, I recommend focusing execution on **Phases 0–5** (Weeks 1–25) as the primary deliverable, with Phases 6–7 as stretch goals. Phase 8 (documentation) is mandatory for research quality.

> [!IMPORTANT]
> **Hardware vs. Simulation**: The architecture supports both physical hardware and software simulators. For an academic setting, the BMS/PCS **simulators** (Modbus TCP servers) can fully replace physical hardware without architectural changes. Confirm whether you have access to any physical BMS/PCS hardware or if we should design the simulators first.

## Open Questions

1. **Target Battery Chemistry**: Is this for LFP (LiFePO₄) or NMC cells? This affects the SoC estimation algorithm (voltage curve characteristics differ significantly) and thermal runaway model parameters.

2. **Grid Market Context**: Which electricity market should the energy optimizer target (e.g., US ISO/RTO such as CAISO/PJM, European TSO, or generic)? This determines dispatch optimization constraints and price signal integration.

3. **Scale for Demonstration**: What capacity should the simulated BESS represent? A typical utility-scale system is 50–200 MW / 200–800 MWh. The simulator configuration and data volumes depend on this.

4. **Cloud Provider Preference**: The architecture is cloud-agnostic (Kubernetes-based). Do you have a preference (AWS, GCP, Azure) or should we design for self-hosted deployment (bare-metal k3s)?

5. **Academic Dataset**: For ML model training, should we integrate public datasets (e.g., NASA PCoE Battery Dataset, CALCE, Oxford Battery Degradation Dataset) or generate synthetic data from the digital twin?

6. **Compliance Standard Priority**: The architecture references IEC 62443, NERC CIP, and IEEE 2030.2.1. Which standard should we focus compliance documentation on for the research paper?
