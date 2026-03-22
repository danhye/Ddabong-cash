# deploy.sh
#!/bin/bash
set -e

echo "Deploy start"

docker compose -f infra/docker-compose.yml up -d --build nginx frontend backend ai

echo "Deploy complete"