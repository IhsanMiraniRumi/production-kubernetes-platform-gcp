#!/bin/bash

set -e

echo "🧹 Checking running containers..."

CONTAINERS=$(docker ps -aq --filter "name=backend" --filter "name=frontend")

if [ ! -z "$CONTAINERS" ]; then
  echo "🛑 Stopping containers..."
  docker stop $CONTAINERS || true

  echo "🗑️ Removing containers..."
  docker rm -f $CONTAINERS || true
else
  echo "✅ No matching containers found"
fi

echo "🧼 Cleaning old images (optional safe prune for this project)..."
docker image prune -f

echo "🔨 Building images from docker-compose..."
docker compose build --no-cache

echo "🚀 Starting services..."
docker compose up -d

echo "📦 Done!"
docker ps
