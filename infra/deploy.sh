# deploy.sh
#!/bin/bash
set -e

echo "Deploy start"

docker compose -f $(dirname "$0")/docker-compose.yml up -d --build nginx frontend backend ai

echo "Deploy complete"