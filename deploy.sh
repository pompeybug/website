#!/bin/bash
# Run on the VPS: ./deploy.sh
# The GitHub Actions deploy key is locked to this script (authorized_keys
# command=), so this file decides what a deploy does.
set -euo pipefail

APP=pcf-website
DIR=~/github/$APP

source ~/.nvm/nvm.sh
cd "$DIR"
BEFORE=$(git rev-parse HEAD)
git pull --ff-only
RUNNING=false
pm2 describe "$APP" > /dev/null 2>&1 && RUNNING=true

# The nightly run should not restart the site when nothing has changed.
if [ "$BEFORE" = "$(git rev-parse HEAD)" ] && [ "$RUNNING" = true ]; then
  echo "Already up to date; nothing to deploy."
  exit 0
fi

npm ci --omit=dev

if [ "$RUNNING" = true ]; then
  pm2 restart "$APP" --update-env
else
  pm2 start npm --name "$APP" --max-memory-restart 350M -- start
  pm2 save
fi

echo "Deploy complete."
