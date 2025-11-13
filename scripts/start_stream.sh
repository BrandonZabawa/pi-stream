#!/usr/bin/env bash
set -euo pipefail

PI_STREAM_NAME="${PI_STREAM_NAME:-cam}"
PI_W=${PI_W:-1280}
PI_H=${PI_H:-720}
PI_FPS=${PI_FPS:-30}
PI_BITRATE="${PI_BITRATE:-2000000}"
PI_GOP="${PI_GOP:-30}"

RTSP_URL="${RTSP_URL:-rtsp://127.0.0.1:8554/${PI_STREAM_NAME}}"

echo "[pi-stream] libcamera-vid -> ffmpeg -> ${RTSP_URL}"

libcamera-vid --inline -t 0 \
  --width ${PI_W} --height ${PI_H} --framerate ${PI_FPS} \
  --codec h264 -o - \
| ffmpeg -loglevel warning -re -i - \
    -c copy -f rtsp -rtsp_transport tcp "${RTSP_URL}"
