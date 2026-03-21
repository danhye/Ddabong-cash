#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)
HOST_FRONTEND="/var/lib/docker/volumes/infra_jenkins_home/_data/workspace/gitlab-deploy/frontend"

docker build --no-cache -t infra-frontend "$HOST_FRONTEND"

docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d nginx frontend backend ai

echo "Deploy complete"