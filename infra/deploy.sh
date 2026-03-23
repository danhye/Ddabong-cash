#!/bin/bash
set -e

echo "===== Deploy Start ====="

SCRIPT_DIR=$(cd $(dirname "$0") && pwd)

# ← 이게 핵심! infra/ 디렉토리로 이동
cd "$SCRIPT_DIR"

docker compose -f docker-compose.yml up -d --build \
  nginx frontend backend ai

echo "===== Deploy Complete ====="