#!/bin/bash
# Deploys the latest main branch to this ALIF API server and starts the service.
# Safe to run more than once. Exits non-zero if the API does not become healthy.
set -euo pipefail

REGION=ap-southeast-2
SECRET_ID=alif/prod/db-credentials
REPO_URL=https://github.com/breathingheart/alif.git
REPO_DIR=/opt/alif-src
APP_PORT=3000

echo "== Installing tools"
dnf install -y git jq nodejs20

echo "== System user"
id alif >/dev/null 2>&1 || useradd --system --home-dir "$REPO_DIR" --shell /sbin/nologin alif

echo "== Fetching latest main"
if [ -d "$REPO_DIR/.git" ]; then
  git -C "$REPO_DIR" fetch --depth 1 origin main
  git -C "$REPO_DIR" reset --hard origin/main
else
  rm -rf "$REPO_DIR"
  git clone --depth 1 --branch main "$REPO_URL" "$REPO_DIR"
fi

echo "== Installing Node packages"
cd "$REPO_DIR/backend"
if [ -f package-lock.json ]; then
  npm ci --omit=dev
else
  npm install --omit=dev
fi
chown -R alif:alif "$REPO_DIR"

echo "== Writing database settings from Secrets Manager"
SECRET=$(aws secretsmanager get-secret-value --region "$REGION" \
  --secret-id "$SECRET_ID" --query SecretString --output text)

cat > /etc/alif.env <<EOF
PORT=${APP_PORT}
DB_HOST=$(echo "$SECRET" | jq -r .host)
DB_PORT=$(echo "$SECRET" | jq -r .port)
DB_NAME=$(echo "$SECRET" | jq -r .dbname)
DB_USER=$(echo "$SECRET" | jq -r .username)
DB_PASSWORD=$(echo "$SECRET" | jq -r .password)
DB_SSL=true
EOF
chmod 600 /etc/alif.env

echo "== Installing systemd service"
cat > /etc/systemd/system/alif-api.service <<'UNIT'
[Unit]
Description=ALIF API
After=network-online.target
Wants=network-online.target

[Service]
User=alif
Group=alif
WorkingDirectory=/opt/alif-src/backend
EnvironmentFile=/etc/alif.env
ExecStart=/usr/bin/node server.js
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable alif-api
systemctl restart alif-api

echo "== Waiting for health check"
for i in $(seq 1 30); do
  if curl -fsS "http://localhost:${APP_PORT}/api/health"; then
    echo
    echo "fix-instance: API is healthy"
    exit 0
  fi
  sleep 2
done

echo "fix-instance: API did not become healthy"
systemctl status alif-api --no-pager || true
journalctl -u alif-api -n 40 --no-pager || true
exit 1