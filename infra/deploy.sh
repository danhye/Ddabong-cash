#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)

# 이전 temp-nginx 컨테이너 정리
docker rm -f temp-nginx 2>/dev/null || true

# infra_jenkins_home 볼륨을 마운트해서 nginx 컨테이너 시작
docker run -d --name temp-nginx \
    -v infra_jenkins_home:/jenkins_home \
    nginx:stable-alpine

# 볼륨을 통해 파일 복사
docker exec temp-nginx cp -r /jenkins_home/workspace/gitlab-deploy/frontend/build/web/. /usr/share/nginx/html/
docker exec temp-nginx cp /jenkins_home/workspace/gitlab-deploy/frontend/nginx.frontend.conf /etc/nginx/conf.d/default.conf

# 이미지로 커밋
docker commit temp-nginx infra-frontend
docker rm -f temp-nginx

docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d nginx frontend backend ai

echo "Deploy complete"