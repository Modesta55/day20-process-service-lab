#!/usr/bin/env bash
set -euo pipefail

LOG_DIR="/var/log/demo-worker"
LOG_FILE="${LOG_DIR}/worker.log"

mkdir -p "${LOG_DIR}"

echo "$(date '+%Y-%m-%d %H:%M:%S') INFO  demo-worker starting (pid=$$)" >> "${LOG_FILE}"

while true; do
  echo "$(date '+%Y-%m-%d %H:%M:%S') INFO  heartbeat: service alive (pid=$$)" >> "${LOG_FILE}"
  sleep 5
done
