# Complete Project Directory Structure & File Explanations

This document expands on the architecture's folder structure, providing a detailed explanation for every folder, subfolder, and file in the project. 

> **Architecture Status: FROZEN**
> The architecture, service boundaries, APIs, database schema, and folder names detailed here are immutable. All future modules will strictly follow this established hierarchy.

---

## Root Directory (`/`)
The root directory contains configuration files for the entire monorepo, orchestrating builds, deployments, and developer environments.

* `README.md`: The main entry point documenting the project's purpose, setup instructions, and high-level architecture.
* `LICENSE`: Open-source or proprietary license definition (e.g., Apache 2.0).
* `docker-compose.yml`: Local development stack configuration (spins up Kafka, TimescaleDB, Redis, Mosquitto, etc.).
* `docker-compose.prod.yml`: Production overrides for Docker Compose (if not using Kubernetes).
* `Makefile`: Centralized script for common tasks (e.g., `make build`, `make test`, `make deploy`).
* `.env.example`: Template for environment variables needed by the system (secrets, DB credentials, API keys).
* `.gitignore`: Specifies intentionally untracked files to ignore in Git.
* `.pre-commit-config.yaml`: Configuration for pre-commit hooks to enforce code formatting, linting, and secret scanning before commits.

---

## `.github/` (CI/CD Pipeline)
GitHub Actions configuration for continuous integration and continuous deployment.

* `workflows/`
  * `ci.yml`: Pipeline for linting, unit testing, building Docker images, and running SAST tools on every PR.
  * `cd-staging.yml`: Automated deployment to the staging Kubernetes cluster upon merging to the `main` branch.
  * `cd-production.yml`: Manual-approval deployment pipeline to the production Kubernetes cluster.
  * `security-scan.yml`: Scheduled weekly pipeline running Trivy (containers), Semgrep (code), and ZAP (APIs).
  * `ml-pipeline.yml`: ML model retraining pipeline triggered on schedule or data drift alerts.
* `CODEOWNERS`: Defines team members responsible for reviewing specific parts of the codebase.
* `pull_request_template.md`: Template for developers to fill out when submitting PRs, ensuring quality checks.

---

## `docs/` (System Documentation)
Comprehensive documentation for architecture, APIs, protocols, security, and operations.

* `architecture/`
  * `system-architecture.md`: The core architecture document (the frozen architecture).
  * `data-flow.md`: Detailed diagrams and explanations of data movement and latency budgets.
  * `network-topology.md`: OT/IT network segmentation, VLAN mapping, and physical site layouts.
  * `diagrams/`: Source files for Mermaid, Draw.io, or Visio diagrams.
* `api/`
  * `openapi-spec.yaml`: OpenAPI 3.1 specification for all REST APIs, used for validation and SDK generation.
  * `grpc-docs/`: Auto-generated documentation for internal gRPC services.
  * `postman-collection.json`: Exported Postman collection for API testing and exploration.
* `protocols/`
  * `modbus-register-map.yaml`: Master mapping of all Modbus registers for supported BMS/PCS devices.
  * `mqtt-topic-spec.md`: Detailed specification of the MQTT topic hierarchy, QoS levels, and payload formats.
  * `opcua-information-model.xml`: OPC UA NodeSet2 XML defining the object-oriented structure of the BESS.
  * `iec61850-scl/`: Substation Configuration Language (SCD/ICD) files for grid protection relay integration.
* `security/`
  * `threat-model.md`: STRIDE threat model identifying potential attack vectors and mitigations.
  * `certificate-architecture.md`: Documentation of the PKI hierarchy, Vault integration, and cert lifecycles.
  * `incident-response-plan.md`: Standard operating procedures for security breaches or anomalies.
  * `compliance-matrix.md`: Mapping of system controls to IEC 62443 and NERC CIP requirements.
* `operations/`
  * `runbook.md`: Day-to-day operational procedures, troubleshooting guides, and common alerts.
  * `deployment-guide.md`: Step-by-step instructions for deploying a new BESS site to the edge and cloud.
  * `disaster-recovery.md`: Playbooks for restoring services from backups (RTO/RPO targets).
* `research/`
  * `literature-review.md`: Academic literature review on battery degradation, predictive maintenance, and energy dispatch.
  * `battery-degradation-models.md`: Mathematical formulations for SPM, P2D, and empirical aging models.
  * `benchmark-results.md`: Logs of system performance (latency, throughput, ML model accuracy).

---

## `edge/` (Tier 1 Edge Computing Layer)
Software running on the physical edge node (e.g., NVIDIA Jetson or Advantech IPC) at the BESS site.

### `edge/gateway/` (Rust Edge Gateway)
The core high-performance rust application interfacing with field hardware.
* `Cargo.toml`: Rust dependency and build manifest.
* `src/`
  * `main.rs`: Entry point initializing the gateway supervisor and spawning asynchronous protocol actors.
  * `config.rs`: Loads and validates YAML configurations and environment variables.
  * `protocols/`
    * `mod.rs`: Module definition for protocol adapters.
    * `modbus_client.rs`: Async Modbus TCP client managing connection pools and polling loops.
    * `can_adapter.rs`: SocketCAN interface for reading raw cell data from CMUs.
    * `opcua_server.rs`: Exposes the IEC 62541 information model to local SCADA via open62541 bindings.
  * `pipeline/`
    * `mod.rs`: Module definition for the data processing pipeline.
    * `normalizer.rs`: Applies scaling factors, unit conversions, and endian swaps to raw device data.
    * `quality_checker.rs`: Runs range checks, Hampel filters for outliers, and flags bad data.
    * `aggregator.rs`: Downsamples high-frequency data into time-windowed aggregates (e.g., 100ms -> 1s).
  * `buffer/`
    * `mod.rs`: Module definition for edge resilience.
    * `store_forward.rs`: Manages the SQLite WAL database for 72h offline data buffering.
    * `priority_queue.rs`: Ensures P0 safety events are dispatched before P3 logs upon reconnection.
  * `mqtt/`
    * `mod.rs`: Module definition for MQTT communication.
    * `publisher.rs`: Handles QoS 1/2 publishing, topic alias mapping, and connection state.
    * `subscriber.rs`: Listens for cloud-to-edge commands and configuration updates.
  * `safety/`
    * `mod.rs`: Module definition for deterministic safety.
    * `interlock_logic.rs`: Hardcoded, allocation-free rules to trigger emergency contactor openings.
    * `watchdog.rs`: Pings the hardware watchdog timer; triggers system reboot if the application hangs.
  * `telemetry/`
    * `metrics.rs`: Exposes internal gateway health metrics (CPU, RAM, buffer size) to local Prometheus.

### `edge/analytics/` (Python Edge Inference)
Performs real-time anomaly detection and SoC estimation using ONNX Runtime.
* `pyproject.toml`: Python dependency definition (Poetry/Pipenv).
* `src/`
  * `__init__.py`: Package initialization.
  * `inference_engine.py`: Loads ONNX models into TensorRT/CPU backend and executes batch inference.
  * `feature_extractor.py`: Computes real-time sliding window features (e.g., moving average, dV/dt) required by models.
  * `model_manager.py`: Handles hot-swapping models without restarting the service and checks model hashes.
  * `models/` (Pre-compiled ONNX binaries)
    * `anomaly_detector.onnx`: Isolation Forest / Autoencoder for detecting anomalous cell behavior.
    * `soc_estimator.onnx`: EKF+LSTM hybrid for real-time State of Charge calculation.
    * `thermal_predictor.onnx`: 1D-CNN for predicting thermal runaway risk.
    * `power_quality.onnx`: Random Forest classifier for grid sag/swell/harmonic detection.
  * `config/`
    * `edge_models.yaml`: Metadata for models (input shapes, threshold values, model versions).

### `edge/hmi/` (Local React Dashboard)
A lightweight web interface served directly from the edge node for on-site operators.
* `package.json`: Node dependencies.
* `vite.config.ts`: Vite build configuration.
* `src/`
  * `App.tsx`: Main React application component.
  * `pages/`
    * `Overview.tsx`: Single-line diagram and live power/SoC readings.
    * `Alarms.tsx`: Local alarm viewer and acknowledgment interface.
    * `Diagnostics.tsx`: Edge node health, connection status to cloud, and buffer fill level.
  * `components/`: Reusable UI components (gauges, buttons, tables).

### `edge/config/`
Configuration files deployed to the edge node.
* `edge-config.yaml`: Master configuration (site ID, cloud MQTT endpoint, logging levels).
* `modbus-device-profiles/`: YAML definitions of register maps for different hardware.
  * `catl-bms-280ah-lfp.yaml`: Profile for CATL battery racks.
  * `byd-bms-blade.yaml`: Profile for BYD systems.
  * `sungrow-pcs-sc2500ud.yaml`: Profile for Sungrow inverters.
* `network/`
  * `firewall-rules.nft`: nftables configuration to lock down the edge node (deny all inbound except local HMI/SSH).
  * `wireguard.conf`: VPN configuration linking the edge node securely to the cloud cluster.
  * `vlan-config.sh`: Script to configure network interfaces for OT, Edge, and DMZ VLANs.

### `edge/deployment/`
Files for building and provisioning edge nodes.
* `Dockerfile.gateway`: Multi-stage build for the Rust gateway.
* `Dockerfile.analytics`: Build for the Python ONNX inference engine.
* `Dockerfile.hmi`: Multi-stage build (Node build -> NGINX static hosting).
* `docker-compose.edge.yml`: Orchestrates the gateway, analytics, HMI, and local Mosquitto broker on the edge node.
* `ansible/`
  * `inventory.yml`: List of edge node IP addresses.
  * `playbook-provision.yml`: Automates OS setup, Docker installation, and VPN configuration.
  * `playbook-harden.yml`: Applies CIS Level 2 hardening benchmarks to the Ubuntu OS.

---

## `cloud/` (Tier 3 Enterprise Cloud Platform)
Microservices, ML pipelines, and stream processors deployed in a Kubernetes cluster.

### `cloud/services/` (Microservices)
Domain-specific microservices orchestrated via Kubernetes and communicating via gRPC/Kafka.

#### `svc-gateway/` (API Gateway - Go)
* `go.mod`: Go module dependencies.
* `cmd/server/main.go`: Entry point, starts the Gin HTTP server.
* `internal/`
  * `middleware/auth.go`: Validates Keycloak JWTs and enforces RBAC/ABAC policies.
  * `middleware/ratelimit.go`: Redis-backed sliding window rate limiter to prevent API abuse.
  * `middleware/cors.go`: Enforces Cross-Origin Resource Sharing policies.
  * `middleware/tracing.go`: Injects OpenTelemetry trace IDs into requests.
  * `routes/`: Maps HTTP endpoints (e.g., `/api/v1/telemetry`) to handlers.
  * `handlers/`: Controller logic for REST endpoints.
  * `websocket/`: Manages the WebSocket hub, client connections, and Redis Pub/Sub fan-out.

#### `svc-telemetry-ingestion/` (Kafka to TSDB - Rust)
* `Cargo.toml`: Rust dependencies.
* `src/`
  * `main.rs`: Entry point.
  * `kafka_consumer.rs`: Connects to Kafka, manages consumer groups, and commits offsets.
  * `schema_validator.rs`: Deserializes Avro payloads using the Confluent Schema Registry.
  * `tsdb_writer.rs`: Buffers telemetry and executes high-throughput batch `COPY` inserts to TimescaleDB.
  * `redis_publisher.rs`: Updates the `latest_state` Redis keys for fast dashboard retrieval.

#### `svc-ems-core/` (EMS Domain Logic - Python)
* `pyproject.toml`: Python dependencies.
* `src/`
  * `domain/battery_model.py`: Domain entities representing the physical battery state.
  * `domain/soc_calculator.py`: Executes the cloud-side Coulomb counting + EKF algorithm.
  * `domain/soh_tracker.py`: Tracks capacity fade over time based on cycle depth and temperature.
  * `domain/dispatch_engine.py`: Validates and executes charge/discharge schedules.
  * `api/rest/`: FastAPI routers exposing EMS endpoints.
  * `api/grpc/`: gRPC servicers for internal communication (e.g., with the Alarm Engine).

#### `svc-predictive-maintenance/` (ML Serving - Python)
* `pyproject.toml`: Python dependencies.
* `src/`
  * `models/soh_predictor.py`, `rul_forecaster.py`, etc.: Wrappers around Triton/MLflow serving endpoints.
  * `serving/triton_config.py`: Configuration for communicating with the NVIDIA Triton inference server.
  * `serving/ab_testing.py`: Logic to route traffic between Champion and Challenger models.
  * `feature_pipeline.py`: Fetches online features from Feast (Redis) to feed into the models.

*(Note: Other services like `svc-alarm-engine`, `svc-energy-optimizer`, `svc-digital-twin`, `svc-reporting`, `svc-asset-management`, `svc-auth`, `svc-audit-log`, `svc-notification`, and `svc-config-manager` follow the same standard Go/Python layouts based on their technology choice.)*

### `cloud/ml/` (Machine Learning Platform)
Pipelines, notebooks, and feature stores for training and evaluating models.

* `training/`
  * `notebooks/`: Jupyter notebooks used strictly for EDA and prototyping (e.g., `01_eda_battery_data.ipynb`).
  * `pipelines/`: Production training scripts executed by Argo Workflows (e.g., `train_soh.py`, `train_rul.py`, `export_onnx.py`).
  * `configs/hyperparams.yaml`: Search spaces and static hyperparameters for Optuna tuning.
  * `configs/argo-workflow.yaml`: Kubernetes DAG definitions for the automated training pipeline.
  * `datasets/`: Scripts to download and preprocess public datasets (NASA PCoE, CALCE, Oxford).
* `feature_store/`
  * `feature_definitions/`: Python files defining Feast feature views, data sources, and entities (cell, module, system).
  * `feast_config.yaml`: Feast configuration pointing to Parquet (offline) and Redis (online).
* `evaluation/`
  * `benchmarks/`: Scripts to calculate RMSE, MAPE, and F1 scores against baseline models.
  * `model_comparison.py`: Logic to decide if a newly trained model outperforms the current Champion.

### `cloud/stream-processing/` (Flink Jobs)
Real-time stream processing on Kafka data.
* `flink-jobs/`
  * `telemetry-normalizer/`: Flink job that cleans data and applies site-specific metadata.
  * `feature-windower/`: Flink job that calculates 1min/1hr aggregates and moving averages for the feature store.
  * `alarm-correlator/`: Flink job that groups related alarms (e.g., cell over-voltage -> module over-voltage) to prevent alarm flooding.

---

## `dashboard/` (Tier 4 Web Dashboard)
React 18 Single Page Application (SPA) for the central control room.

* `package.json`, `tsconfig.json`, `vite.config.ts`: Node, TypeScript, and Vite configurations.
* `src/`
  * `main.tsx`: React DOM entry point, providing Context providers (QueryClient, Auth).
  * `App.tsx`: Root component handling routing layouts.
  * `routes/`: Page-level components corresponding to the 5-level dashboard hierarchy (e.g., `site-overview.tsx`, `alarms.tsx`).
  * `components/ui/`: Dumb, reusable design system components (buttons, modals, tooltips).
  * `components/charts/`: Complex D3/ECharts visualizations (e.g., `BatteryHeatmap.tsx`, `PowerFlowSLD.tsx`).
  * `hooks/useWebSocket.ts`, `useTelemetry.ts`: Custom React hooks for data fetching and real-time streams.
  * `stores/telemetryStore.ts`: Zustand global state for caching the latest real-time telemetry frame.
  * `services/api.ts`, `websocket.ts`: Axios API client and WebSocket connection manager.
  * `types/`: TypeScript interfaces corresponding to the API JSON schemas.
  * `styles/`: CSS variables for themes (dark/light) and component-specific styles.

---

## `simulators/` (Hardware Simulation)
Software simulators for development, testing, and academic demonstration without physical hardware.

* `bms-simulator/` (Modbus TCP BMS Server)
  * `src/bms_sim.py`: Runs a Modbus TCP server on port 502, responding to FC03/FC04 requests.
  * `src/cell_model.py`: A Thevenin equivalent circuit model simulating realistic cell voltage dynamics during charge/discharge.
  * `src/register_map.py`: Maps the simulated data to the Modbus registers defined in the protocol spec.
  * `src/degradation_sim.py`: Adds noise and gradual capacity fade to simulate aging over time.
  * `profiles/`: YAML scenario files defining behavior (e.g., `normal_cycling.yaml`, `thermal_event.yaml` to trigger alarms).
* `pcs-simulator/`: Simulates an inverter responding to dispatch setpoints and outputting AC power metrics.
* `grid-simulator/`: Generates synthetic grid frequency and pricing data to test the Energy Optimizer.
* `load-generator/`: Locust scripts to bombard the API and ingestion pipeline to verify performance limits.

---

## `infrastructure/` (DevOps & IaC)
Code to provision and manage the cloud environment.

* `kubernetes/` (Kubernetes Manifests)
  * `base/namespaces.yaml`, `network-policies.yaml`: Foundational k8s resources and zero-trust pod network rules.
  * `apps/`: Helm values and manifests for third-party tools (Kafka Strimzi, TimescaleDB Patroni, Keycloak, Vault).
  * `services/`: Deployment, Service, and HPA manifests for the custom microservices.
  * `overlays/`: Kustomize environments (dev, staging, prod) injecting specific ConfigMaps and replicas.
* `terraform/`: Infrastructure as Code to provision the managed Kubernetes cluster (EKS/GKE), networking, and cloud storage (if not on-premise).
* `monitoring/`
  * `grafana-dashboards/`: Exported JSON dashboards for BESS metrics and system health.
  * `prometheus-rules/`: Alertmanager rules for infrastructure failures (e.g., `KafkaLagTooHigh`, `PodCrashLoop`).
  * `loki-config.yaml`: Configuration for scraping container logs.

---

## `security/` (Cybersecurity Configurations)
Policies and configurations for the IEC 62443 zero-trust architecture.

* `pki/`: Scripts to bootstrap the offline Root CA and initialize Vault PKI.
* `policies/`
  * `keycloak-realm-export.json`: Pre-configured Realm with Roles (Operator, Engineer), Client IDs, and Auth flows.
  * `opa-policies/api-authorization.rego`: Open Policy Agent rules defining exactly which roles can access which API paths.
* `scanning/`: Configuration files for Trivy (containers), ZAP (DAST), and Semgrep (SAST) CI pipeline stages.

---

## `tests/` (Quality Assurance)
Comprehensive testing suites across the stack.

* `integration/`: Tests verifying microservice interactions (e.g., API Gateway -> EMS Core).
* `e2e/`: Playwright scripts simulating user actions in the Dashboard to verify end-to-end flow.
* `performance/`: Load testing scripts (Locust, k6) validating the 50k msg/s ingestion and API response limits.

---

## `proto/` & `shared/` (Shared Contracts)
Centralized source of truth for cross-service communication to prevent schema drift.

* `proto/`: Protobuf definition files (`telemetry.proto`, `alarm.proto`) compiled into Go/Python/Rust stubs for gRPC.
* `shared/schemas/avro/`: Avro schemas defining the structure of Kafka messages.
* `shared/schemas/json-schema/`: JSON Schemas used for REST API request/response validation.
* `shared/constants/`: Shared enums, alarm codes, and physics unit conversion factors used across all languages.
