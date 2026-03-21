#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(dirname "$0")
PROJECT_ROOT=$(realpath "$SCRIPT_DIR/..")

cd "$PROJECT_ROOT/frontend"
docker build --no-cache -t infra-frontend .

cd "$SCRIPT_DIR"
docker compose -f docker-compose.yml up -d nginx frontend backend ai

echo "Deploy complete"