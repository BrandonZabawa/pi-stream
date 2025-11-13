SVC_DIR=/etc/systemd/system
BIN_DIR=/usr/local/bin
ETC_DIR=/etc/pi-stream
MEDIAMTX_DIR=/opt/mediamtx

# Override ARCH=armv7 for 32-bit OS; default arm64 for Pi OS 64-bit.
ARCH ?= arm64

.PHONY: install enable start stop status logs uninstall enable-http start-http stop-http restart

install:
	# deps
	sudo apt update
	sudo apt -y install libcamera-apps ffmpeg curl jq netcat-traditional
	# config
	sudo mkdir -p $(ETC_DIR)
	sudo cp -f mediamtx.yml $(ETC_DIR)/
	# mediamtx
	sudo mkdir -p $(MEDIAMTX_DIR)
	curl -L -o /tmp/mediamtx.tgz https://github.com/bluenviron/mediamtx/releases/latest/download/mediamtx_linux_$(ARCH).tar.gz
	sudo tar -xzf /tmp/mediamtx.tgz -C $(MEDIAMTX_DIR)
	sudo chmod +x $(MEDIAMTX_DIR)/mediamtx
	# scripts
	sudo install -m 0755 scripts/start_stream.sh $(BIN_DIR)/pi-start-stream
	sudo install -m 0755 scripts/healthcheck.sh $(BIN_DIR)/pi-stream-health
	# services
	sudo cp -f systemd/mediamtx.service $(SVC_DIR)/
	sudo cp -f systemd/stream-picam.service $(SVC_DIR)/
	# optional HTTP control files
	sudo install -m 0755 scripts/http_control.py /opt/pi-stream-http_control.py
	sudo cp -f systemd/pi-stream-http.service $(SVC_DIR)/
	sudo systemctl daemon-reload

enable:
	sudo systemctl enable mediamtx.service
	sudo systemctl enable stream-picam.service

start:
	sudo systemctl start mediamtx.service
	sleep 1
	sudo systemctl start stream-picam.service

stop:
	- sudo systemctl stop stream-picam.service
	- sudo systemctl stop mediamtx.service

restart:
	sudo systemctl restart stream-picam.service

status:
	systemctl --no-pager status mediamtx.service || true
	echo "----"
	systemctl --no-pager status stream-picam.service || true

logs:
	journalctl -u mediamtx.service -u stream-picam.service -n 200 --no-pager

uninstall:
	make stop
	- sudo systemctl disable mediamtx.service stream-picam.service pi-stream-http.service
	- sudo rm -f $(SVC_DIR)/mediamtx.service $(SVC_DIR)/stream-picam.service $(SVC_DIR)/pi-stream-http.service
	- sudo rm -rf $(MEDIAMTX_DIR)
	- sudo rm -rf $(ETC_DIR)
	- sudo rm -f $(BIN_DIR)/pi-start-stream $(BIN_DIR)/pi-stream-health /opt/pi-stream-http_control.py
	sudo systemctl daemon-reload

# Optional HTTP control (enable/start/stop)
enable-http:
	sudo systemctl enable pi-stream-http.service

start-http:
	sudo systemctl start pi-stream-http.service

stop-http:
	- sudo systemctl stop pi-stream-http.service
