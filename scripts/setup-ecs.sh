#!/bin/bash

set -e

source .env

echo "=============================="
echo "  DeployPilot ECS Setup"
echo "=============================="

echo "[1/4] Creating ECR repositories..."
aws ecr create-repository \
  --repository-name $ECR_REPO_USER \
  --region $AWS_REGION \
  2>/dev/null || echo "  → user-service repo already exists"

aws ecr create-repository \
  --repository-name $ECR_REPO_ORDER \
  --region $AWS_REGION \
  2>/dev/null || echo "  → order-service repo already exists"

echo "[2/4] Creating ECS cluster..."
aws ecs create-cluster \
  --cluster-name $ECS_CLUSTER \
  --region $AWS_REGION \
  2>/dev/null || echo "  → Cluster already exists"

echo "[3/4] Registering task definitions..."

cat > /tmp/user-task-def.json << EOF
{
  "family": "deploypilot-user-service",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "user-service",
      "image": "${DOCKER_REGISTRY}/${ECR_REPO_USER}:latest",
      "portMappings": [
        {
          "containerPort": 3001,
          "protocol": "tcp"
        }
      ],
      "healthCheck": {
        "command": ["CMD-SHELL", "wget --spider -q http://localhost:3001/health || exit 1"],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 10
      },
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/deploypilot-user-service",
          "awslogs-region": "${AWS_REGION}",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
EOF

aws ecs register-task-definition \
  --cli-input-json file:///tmp/user-task-def.json \
  --region $AWS_REGION

cat > /tmp/order-task-def.json << EOF
{
  "family": "deploypilot-order-service",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "order-service",
      "image": "${DOCKER_REGISTRY}/${ECR_REPO_ORDER}:latest",
      "portMappings": [
        {
          "containerPort": 3002,
          "protocol": "tcp"
        }
      ],
      "healthCheck": {
        "command": ["CMD-SHELL", "wget --spider -q http://localhost:3002/health || exit 1"],
        "interval": 30,
        "timeout": 5,
        "retries": 3,
        "startPeriod": 10
      },
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/deploypilot-order-service",
          "awslogs-region": "${AWS_REGION}",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
EOF

aws ecs register-task-definition \
  --cli-input-json file:///tmp/order-task-def.json \
  --region $AWS_REGION

echo "[4/4] ECS setup complete!"
echo ""
echo "Next steps:"
echo "  1. Run './scripts/deploy.sh' to build and push images"
echo "  2. Create ECS services via AWS Console or CLI"
echo "  3. Run './scripts/health-check.sh' to verify"