#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)
BUILD_WEB="/var/lib/docker/volumes/infra_jenkins_home/_data/workspace/gitlab-deploy/frontend/build/web"

docker run -d --name temp-nginx nginx:stable-alpine
docker cp "$BUILD_WEB/." temp-nginx:/usr/share/nginx/html/
docker cp "$SCRIPT_DIR/../frontend/nginx.frontend.conf" temp-nginx:/etc/nginx/conf.d/default.conf
docker commit temp-nginx infra-frontend
docker rm -f temp-nginx

docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d nginx frontend backend ai

echo "Deploy complete"