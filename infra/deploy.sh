#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)
BUILD_WEB="/var/lib/docker/volumes/infra_jenkins_home/_data/workspace/gitlab-deploy/frontend/build/web"

docker build --no-cache -t infra-frontend - <<'EOF'
FROM nginx:stable-alpine
COPY nginx.frontend.conf /etc/nginx/conf.d/default.conf
EOF

docker run -d --name temp-frontend infra-frontend || true
docker cp "$BUILD_WEB/." temp-frontend:/usr/share/nginx/html/
docker commit temp-frontend infra-frontend
docker rm -f temp-frontend

docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d nginx frontend backend ai

echo "Deploy complete"