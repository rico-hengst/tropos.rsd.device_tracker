#!/bin/bash

# Script to create a systemd unit file for the device_tracker application served via flask test server or via gunicorn balancer
# Usage: see also ./create_systemd_gunicorn_service.sh -h

set -euo pipefail

SERVICE_DIR="$(pwd)"
PROJECT_ROOT="$(dirname "$SERVICE_DIR")"
PROJECT_ROOT="$(dirname "$PROJECT_ROOT")"
APP_DIR="${PROJECT_ROOT}"
DEFAULT_APP_NAME="gunicorn_device_tracker"
DEFAULT_PORT="5555"
DEFAULT_CONFIG_PATH="${PROJECT_ROOT}/config/dv.config"

APP_NAME="${DEFAULT_APP_NAME}"
PORT="${DEFAULT_PORT}"
CONFIG_PATH="${DEFAULT_CONFIG_PATH}"

usage() {
    cat <<EOF
Usage: $0 [-n application_name] [-p port_number] [-c APP_CONFIG_PATH]

Options:
    -n  Application name (default: ${DEFAULT_APP_NAME})
    -p  Port number (default: ${DEFAULT_PORT})
    -c  APP_CONFIG_PATH (default: ${DEFAULT_CONFIG_PATH})
    -h  Show this help message

The systemd unit file will be created at: ${SERVICE_DIR}/${APP_NAME}.service
EOF
    exit 1
}

while getopts "n:p:c:h" opt; do
    case ${opt} in
        n) APP_NAME="${OPTARG}" ;;
        p) PORT="${OPTARG}" ;;
        c) CONFIG_PATH="${OPTARG}" ;;
        h) usage ;;
        *) usage ;;
    esac
done

SERVICE_FILE="${SERVICE_DIR}/${APP_NAME}.service"


CONDA_ENVNAME="$(command -v conda >/dev/null 2>&1 && echo "$CONDA_DEFAULT_ENV" || echo "")"
CONDA_DIR="$(command -v conda >/dev/null 2>&1 && echo "$CONDA_PREFIX" || echo "")"


cat <<EOF > "${SERVICE_FILE}"
[Unit]
Description=${APP_NAME} flask web application
After=network.target

[Service]
Type=simple
User=$(whoami)
WorkingDirectory=${APP_DIR}
Environment="PATH=${CONDA_DIR}/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
Environment="APP_CONFIG_PATH=${CONFIG_PATH}"
ExecStart=/bin/bash -lc 'gunicorn --workers 3 --bind 0.0.0.0:${PORT} dv_app:app'
Restart=on-failure
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "Created systemd service file: ${SERVICE_FILE}"
echo ""
echo "To install and run the service:"
echo "  sudo cp ${SERVICE_FILE} /etc/systemd/system/"
echo "  sudo systemctl daemon-reload"
echo "  sudo systemctl enable ${APP_NAME}"
echo "  sudo systemctl start ${APP_NAME}"
echo "  sudo systemctl status ${APP_NAME}"
echo "If errors occurs: "
echo "  systemd-analyze verify /etc/systemd/system/${APP_NAME}.service"
echo "How to disable a service?"
echo "  sudo systemctl stop ${APP_NAME}"
echo "  sudo systemctl disable ${APP_NAME}"
echo "  sudo rm /etc/systemd/system/${APP_NAME}.service"

