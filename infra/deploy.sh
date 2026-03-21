#!/bin/bash
set -e

echo "Deploy start"

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)

# 이전 temp-nginx 컨테이너 정리
docker rm -f temp-nginx 2>/dev/null || true

# nginx 컨테이너 시작
docker run -d --name temp-nginx nginx:stable-alpine

# Jenkins 컨테이너에서 호스트로 파일 복사
docker cp jenkins:/var/jenkins_home/workspace/gitlab-deploy/frontend/build/web/. temp-nginx:/usr/share/nginx/html/
docker cp jenkins:/var/jenkins_home/workspace/gitlab-deploy/frontend/nginx.frontend.conf temp-nginx:/etc/nginx/conf.d/default.conf

# 이미지로 커밋
docker commit temp-nginx infra-frontend
docker rm -f temp-nginx

docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d nginx frontend backend ai

echo "Deploy complete"