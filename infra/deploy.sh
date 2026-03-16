#!/bin/bash
set -e

echo "Deploy start"

docker compose -f infra/docker-compose.yml down
docker compose -f infra/docker-compose.yml up -d

echo "Deploy complete"