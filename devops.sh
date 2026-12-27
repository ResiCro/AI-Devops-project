#!/usr/bin/env bash

#!/usr/bin/env bash

set -Eeuo pipefail

# Configuration
readonly SCRIPT_NAME="$(basename "$0")"
readonly LOG_FILE="${LOG_FILE:-/dev/stderr}"

# Logging
log() {
    local level="$1"
    shift
    printf '%s [%s] [%s] %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" \
        "$SCRIPT_NAME" "$level" "$*" >&2
}

# Error handling
cleanup() {
    local exit_code=$?
    if (( exit_code != 0 )); then
        log ERROR "Script failed with exit code ${exit_code}."
        log ERROR "Check the logs above for details."
    fi
    exit "$exit_code"
}

trap cleanup EXIT
trap 'log ERROR "Command failed at line ${LINENO}: ${BASH_COMMAND}"' ERR
trap 'log WARN "Received termination signal."; exit 130' INT
trap 'log WARN "Received termination signal."; exit 143' TERM

# Step 1: Verify Node.js
log INFO "Checking Node.js installation..."

if ! command -v node >/dev/null 2>&1; then
    log ERROR "Node.js is not installed or not available in PATH."
    exit 1
fi

log INFO "Node.js detected: $(node --version)"

# Step 2: Verify npm
log INFO "Checking npm installation..."

if ! command -v npm >/dev/null 2>&1; then
    log ERROR "npm is not installed or not available in PATH."
    exit 1
fi

log INFO "npm detected: $(npm --version)"

# Step 3: Verify application entry point
if [[ ! -f "index.js" ]]; then
    log ERROR "Application entry point 'index.js' not found."
    exit 1
fi

# Step 4: Install dependencies
log INFO "Installing project dependencies..."

if npm install; then
    log INFO "Dependencies installed successfully."
else
    log ERROR "Dependency installation failed."
    exit 1
fi

# Step 5: Stop running Node.js processes
log INFO "Stopping running Node.js processes..."

node_pids="$(pgrep -x node || true)"

if [[ -n "$node_pids" ]]; then
    while IFS= read -r pid; do
        kill "$pid"
    done <<< "$node_pids"
    log INFO "Running Node.js processes stopped."
else
    log INFO "No running Node.js processes found."
fi

# Step 6: Start application
log INFO "Starting application..."

node index.js

log INFO "Application exited successfully."