#!/usr/bin/env bash
set -euo pipefail

mkdir -p target/logs

appium server \
  --address 127.0.0.1 \
  --port 4723 \
  --log target/logs/appium.log \
  --log-timestamp \
  --log-no-colors > /dev/null 2>&1 &
APPIUM_PID=$!
trap 'kill "$APPIUM_PID" >/dev/null 2>&1 || true' EXIT

echo "Waiting for Appium server to be ready..."
READY=false
for _ in $(seq 1 30); do
  if curl -s http://127.0.0.1:4723/status | grep -q '"ready":true'; then
    READY=true
    break
  fi
  sleep 2
done

if [ "$READY" != "true" ]; then
  echo "Appium server failed to start."
  cat target/logs/appium.log || true
  exit 1
fi

curl -s http://127.0.0.1:4723/status | python3 -m json.tool
adb devices

mvn test \
  -Dcucumber.tags="${CUCUMBER_TAGS:-@smoke}" \
  --no-transfer-progress
