#!/bin/bash

# Script to create a systemd unit file for a Flask application
# Usage: ./create_systemd_service.sh [-n application_name] [-p port_number] [-c APP_CONFIG_PATH]

set -euo pipefail

SERVICE_DIR="$(pwd)"
PROJECT_ROOT="$(dirname "$SERVICE_DIR")"
PROJECT_ROOT="$(dirname "$PROJECT_ROOT")"
APP_DIR="${PROJECT_ROOT}/src"
DEFAULT_APP_NAME="device-tracker"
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

cat <<EOF > "${SERVICE_FILE}"
[Unit]
Description=${APP_NAME} Flask Application
After=network.target

[Service]
Type=simple
User=$(whoami)
WorkingDirectory=${APP_DIR}
Environment=APP_CONFIG_PATH=${CONFIG_PATH}
ExecStart=/usr/bin/flask --debug --app dv_app.py run --host 0.0.0.0 --port ${PORT}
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
