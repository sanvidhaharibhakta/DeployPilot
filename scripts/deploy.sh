#!/bin/bash

set -e

source .env

echo "=============================="
echo "  DeployPilot Deployment"
echo "=============================="

echo "[1/5] Logging into AWS ECR..."
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $DOCKER_REGISTRY

echo "[2/5] Building Docker images..."
docker build -t $ECR_REPO_USER:latest ./microservices/user-service
docker build -t $ECR_REPO_ORDER:latest ./microservices/order-service

VERSION=$(date +%Y%m%d-%H%M%S)

echo "[3/5] Tagging images with version: $VERSION..."
docker tag $ECR_REPO_USER:latest $DOCKER_REGISTRY/$ECR_REPO_USER:$VERSION
docker tag $ECR_REPO_USER:latest $DOCKER_REGISTRY/$ECR_REPO_USER:latest
docker tag $ECR_REPO_ORDER:latest $DOCKER_REGISTRY/$ECR_REPO_ORDER:$VERSION
docker tag $ECR_REPO_ORDER:latest $DOCKER_REGISTRY/$ECR_REPO_ORDER:latest

echo "[4/5] Pushing images to ECR..."
docker push $DOCKER_REGISTRY/$ECR_REPO_USER:$VERSION
docker push $DOCKER_REGISTRY/$ECR_REPO_USER:latest
docker push $DOCKER_REGISTRY/$ECR_REPO_ORDER:$VERSION
docker push $DOCKER_REGISTRY/$ECR_REPO_ORDER:latest

echo "[5/5] Updating ECS services..."
aws ecs update-service \
  --cluster $ECS_CLUSTER \
  --service $ECS_SERVICE_USER \
  --force-new-deployment \
  --region $AWS_REGION

aws ecs update-service \
  --cluster $ECS_CLUSTER \
  --service $ECS_SERVICE_ORDER \
  --force-new-deployment \
  --region $AWS_REGION

echo ""
echo "Deployment complete! Version: $VERSION"
echo "Run './scripts/health-check.sh' to verify."