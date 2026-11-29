#!/bin/bash

set -euo pipefail

cd /opt/leitura

echo "Authenticating with AWS ECR..."

aws ecr get-login-password --region eu-west-1 \
  | docker login --username AWS --password-stdin "${ECR_REGISTRY:?required}"

echo "Pulling production images..."

docker compose \
  -p leitura-production \
  --env-file .env.production \
  -f docker-compose.production.yml \
  pull

echo "Starting production services..."

docker compose \
  -p leitura-production \
  --env-file .env.production \
  -f docker-compose.production.yml \
  up -d --remove-orphans --wait --wait-timeout 180

echo "Checking service status..."

docker compose \
  -p leitura-production \
  --env-file .env.production \
  -f docker-compose.production.yml \
  ps

echo "Deployment completed successfully."
