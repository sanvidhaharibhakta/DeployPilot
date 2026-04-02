# DeployPilot

Automated CI/CD pipeline for containerized microservices using Jenkins, Docker, GitHub Actions, and AWS ECS.

## Features
- Automated build, test, and deployment pipelines
- Docker-based staging environments
- Rollback automation for zero-downtime deployments
- Health check monitoring

## Tech Stack
- Jenkins
- Docker
- GitHub Actions
- AWS ECS
- Bash

## Quick Start

### Run locally
```bash
docker-compose up --build
```

### Run tests
```bash
cd microservices/user-service && npm test
cd microservices/order-service && npm test
```

### Health check
```bash
bash scripts/health-check.sh
```