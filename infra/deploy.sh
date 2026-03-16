#!/bin/bash
set -e

echo "Deploy start"

docker compose -f infra/docker-compose.yml up -d --build

echo "Deploy complete"