# pi-stream (Raspberry Pi 5 + Pi Camera 3 → RTSP)

## Install & run
```bash
make install              # downloads MediaMTX, installs scripts/services
make enable               # autostart on boot (mediamtx + stream)
make start                # start now
make status               # check services
pi-stream-health rtsp://127.0.0.1:8554/cam
# pi-stream
