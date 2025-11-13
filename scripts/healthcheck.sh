#!/usr/bin/env bash
set -euo pipefail
RTSP_URL="${1:-rtsp://127.0.0.1:8554/cam}"
echo -n "Probing ${RTSP_URL} ... "
if ffprobe -v error -rtsp_transport tcp -timeout 2000000 -i "${RTSP_URL}" \
     -show_streams -select_streams v:0 >/dev/null 2>&1; then
  echo "OK"
  exit 0
else
  echo "FAIL"
  exit 1
fi
