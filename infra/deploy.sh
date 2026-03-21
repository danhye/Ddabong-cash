#!/bin/bash
set -e

echo "Deploy start"

docker compose -f $(dirname "$0")/docker-compose.yml build --no-cache
docker compose -f $(dirname "$0")/docker-compose.yml up -d nginx frontend backend ai

echo "Deploy complete"