#!/bin/bash
set -e
 
echo "===== Deploy Start ====="
 
SCRIPT_DIR=$(cd $(dirname "$0") && pwd)
 
# 서비스 빌드 & 재시작 (jenkins, db, redis 제외)
docker compose -f "$SCRIPT_DIR/docker-compose.yml" up -d --build \
  nginx frontend backend ai
 
echo "===== Deploy Complete ====="
 