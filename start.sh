#!/usr/bin/env bash

set -e

echo "Step 1: Checking if Node.js is installed..."
if ! command -v node >/dev/null 2>&1; then
    echo "Error: Node.js is not installed."
    exit 1
fi
echo "Node.js is installed."

echo "Step 2: Installing dependencies..."
npm install
echo "Dependencies installed successfully."

echo "Step 3: Starting the application..."
node index.js
