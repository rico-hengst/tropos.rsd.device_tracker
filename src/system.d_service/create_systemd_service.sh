#!/bin/bash

# Script to create a systemd unit file for the device_tracker application served via flask test server or via gunicorn balancer
# Usage: see also ./create_systemd_service.sh -h

set -euo pipefail

# Define variables
SERVICE_DIR="$(pwd)"
PROJECT_ROOT="$(dirname "$SERVICE_DIR")"
APP_DIR="${PROJECT_ROOT}"
DEFAULT_APP_NAME="device_tracker_improved"
DEFAULT_PORT="5555"
DEFAULT_CONFIG_PATH="${PROJECT_ROOT}/../config/dv.config"
PYTHON_ENV_MANAGER=""
PYTHON_ENV_DIR=""
GUNICORN_FLAG=0

APP_NAME="${DEFAULT_APP_NAME}"
PORT="${DEFAULT_PORT}"
CONFIG_PATH="${DEFAULT_CONFIG_PATH}"

# usage helper function
usage() {
    cat <<EOF
Usage: $0 [-n application_name] [-e environment manager] [-g] [-p port_number] [-c APP_CONFIG_PATH]

Options:
    -n  Application name (default: ${DEFAULT_APP_NAME})
    -e  Environment manager REQUIRED (conda | venv)
    -g  gunicorn will be used as balancer (otherwise flask test server)
    -p  Port number (default: ${DEFAULT_PORT})
    -c  APP_CONFIG_PATH (default: ${DEFAULT_CONFIG_PATH})
    -h  Show this help message

The systemd unit file will be created at: ${SERVICE_DIR}/${APP_NAME}.service
EOF
    exit 1
}

# Getopts configuration
while getopts "n:e:gp:c:h" opt; do
    case ${opt} in
        n) APP_NAME="${OPTARG}" ;;
        e) PYTHON_ENV_MANAGER="${OPTARG}" ;;
        g) GUNICORN_FLAG=1 ;; # no value required
        p) PORT="${OPTARG}" ;;
        c) CONFIG_PATH="${OPTARG}" ;;
        h) usage ;;
        *) usage ;;
    esac
done

### Start

# Enforce that PYTHON_ENV_MANAGER was actually provided
if [[ -z "$PYTHON_ENV_MANAGER" ]]; then
  echo "Error: -e is required" >&2
  usage
fi

# Define PYTHON_ENV_DIR, based on the used PYTHON_ENV_MANAGER
if [ "$PYTHON_ENV_MANAGER" == "conda" ]; then
    PYTHON_ENV_DIR="$(command -v conda >/dev/null 2>&1 && echo "$CONDA_PREFIX" || echo "")"
elif [ "$PYTHON_ENV_MANAGER" == "venv" ]; then
    PYTHON_ENV_DIR=$(echo ${VIRTUAL_ENV:-}) # :- useful if variable not exists
else
    echo "Error: -e PYTHON_ENV_MANAGER have to be conda or venv" >&2
    usage
fi

# Check if PYTHON_ENV_DIR exists
if [ ${#PYTHON_ENV_DIR} == 0 ]; then
    echo "Error: not able to detect PYTHON_ENV_DIR via PYTHON_ENV_MANAGER: $PYTHON_ENV_MANAGER"
    usage
fi

# Provide EXECSTART variable, depends on -g GUNICORN_FLAG
EXECSTART=""
if [ $GUNICORN_FLAG == 0 ]; then
    EXECSTART="flask --app dv_app.py run --host 0.0.0.0 --port ${PORT}"
    echo "### Flask test server will be used in EXECSTART"
    echo "### $EXECSTART"
elif [ $GUNICORN_FLAG == 1 ]; then
    EXECSTART="gunicorn --workers 3 --bind 0.0.0.0:${PORT} dv_app:app"
    echo "### unicorn balancer will be used in EXECSTART"
    echo "### $EXECSTART"
fi
    


SERVICE_FILE="${SERVICE_DIR}/${APP_NAME}.service"

# Start write service file
cat <<EOF > "${SERVICE_FILE}"
[Unit]
Description=${APP_NAME} flask web application
After=network.target

[Service]
Type=simple
User=$(whoami)
WorkingDirectory=${APP_DIR}
Environment="PATH=${PYTHON_ENV_DIR}/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin"
Environment="APP_CONFIG_PATH=${CONFIG_PATH}"
ExecStart=/bin/bash -lc '${EXECSTART}'
Restart=on-failure
RestartSec=5
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
# Stop write service file

# Comment to install/uninstall service file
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

### Stop
