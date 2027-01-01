#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077

# Generate local credentials only on the first run.
if [[ ! -f .env && ! -f .devcontainer/mysql.env ]]; then
  if [[ -d .mysql-data ]]; then
    echo "Existing DB data found but settings are missing; restore settings or ask your teacher."
    exit 1
  fi
  dbpw=$(node -p 'require("node:crypto").randomBytes(24).toString("hex")')
  secret=$(node -p 'require("node:crypto").randomBytes(32).toString("hex")')
  cat > .env <<ENV
PORT=3000
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=fixit_db
DB_USER=fixit_app
DB_PASSWORD=$dbpw
SESSION_SECRET=$secret
ENV
  cat > .devcontainer/mysql.env <<ENV
MYSQL_DATABASE=fixit_db
MYSQL_USER=fixit_app
MYSQL_PASSWORD=$dbpw
MYSQL_RANDOM_ROOT_PASSWORD=yes
ENV
elif [[ ! -f .env || ! -f .devcontainer/mysql.env ]]; then
  echo "A local configuration file is missing. Restore it; do not reset your database."
  exit 1
fi

# Wait for the Docker-in-Docker service.
for attempt in {1..60}; do
  if docker info >/dev/null 2>&1; then break; fi
  sleep 2
done
docker info >/dev/null

# Keep MySQL data inside the ignored workspace folder.
mkdir -p .mysql-data
if docker container inspect fixit-mysql >/dev/null 2>&1; then
  if [[ "$(docker inspect -f '{{.State.Running}}' fixit-mysql)" != "true" ]]; then
    docker start fixit-mysql >/dev/null
  fi
else
  docker run -d --name fixit-mysql \
    --restart unless-stopped \
    --env-file .devcontainer/mysql.env \
    --mount "type=bind,source=$(pwd -P)/.mysql-data,target=/var/lib/mysql" \
    -p 127.0.0.1:3306:3306 mysql:8.4 >/dev/null
fi

# Copy MySQL's RSA public key for secure Node.js app-user authentication.
for attempt in {1..30}; do
  if docker cp fixit-mysql:/var/lib/mysql/public_key.pem .devcontainer/mysql-public-key.pem 2>/dev/null; then
    break
  fi
  sleep 1
done
[[ -f .devcontainer/mysql-public-key.pem ]] || {
  echo "MySQL public key is unavailable. Ask your teacher; do not delete .mysql-data."
  exit 1
}

# Verify an actual app-user connection, not just a running process.
for attempt in {1..90}; do
  if node scripts/check-environment.js >/dev/null 2>&1; then
    echo "MySQL environment ready. Run: npm run check:env"
    exit 0
  fi
  sleep 2
done
echo "MySQL did not become ready. Ask your teacher; do not delete .mysql-data."
exit 1
