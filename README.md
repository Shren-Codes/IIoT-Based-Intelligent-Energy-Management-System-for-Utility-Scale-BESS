# IIoT-Based Intelligent Energy Management System (EMS)

Enterprise-grade system for Utility-Scale Battery Energy Storage Systems (BESS).

## Status
- **Architecture**: FROZEN (v2.0)
- **Milestone**: 1.1 (Technical Debt Elimination Complete)
- **Readiness**: Production-Ready for Business Logic Implementation

## Architecture
This project adheres to a strict Clean Architecture, Domain-Driven Design (DDD), and an Event-Driven architecture across microservices.

## Tech Stack
- **Backend**: Python 3.12, FastAPI, SQLAlchemy (Async), Redis, TimescaleDB
- **Edge**: Rust (Gateway), Python (ONNX Inference)
- **Frontend**: React 18, TypeScript, Vite, Material UI
- **DevOps**: Docker, Kubernetes, GitHub Actions

## Deployment & Installation
1. Clone the repository.
2. Ensure Docker Desktop is running.
3. Run `make start-dev` to spin up TimescaleDB, Redis, and RabbitMQ.
4. Run `alembic upgrade head` to apply database migrations.

## Developer Guide
All backend services follow strict presentation/application/domain/infrastructure separation. The Shared Kernel manages inter-service communication via the Event Bus.
