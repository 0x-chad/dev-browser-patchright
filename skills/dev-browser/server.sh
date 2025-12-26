#!/bin/bash

# Get the directory where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Change to the script directory
cd "$SCRIPT_DIR"

# Parse command line arguments
HEADLESS=false
FOREGROUND=false
while [[ "$#" -gt 0 ]]; do
    case $1 in
        --headless) HEADLESS=true ;;
        --foreground) FOREGROUND=true ;;
        *) echo "Unknown parameter: $1"; exit 1 ;;
    esac
    shift
done

echo "Installing dependencies..."
npm install

echo "Starting dev-browser server..."
export HEADLESS=$HEADLESS

LOG_FILE="$SCRIPT_DIR/tmp/server.log"
mkdir -p "$SCRIPT_DIR/tmp"

if [ "$FOREGROUND" = true ]; then
    # Run in foreground (for debugging)
    npx tsx scripts/start-server.ts
else
    # Run with nohup so it survives terminal/session close
    nohup npx tsx scripts/start-server.ts > "$LOG_FILE" 2>&1 &
    PID=$!

    # Wait for server to be ready
    echo "Waiting for server to start (log: $LOG_FILE)..."
    for i in {1..30}; do
        if grep -q "Ready" "$LOG_FILE" 2>/dev/null; then
            echo ""
            tail -10 "$LOG_FILE"
            echo ""
            echo "Server running in background (PID: $PID)"
            echo "Log file: $LOG_FILE"
            echo "To stop: kill $PID (or: lsof -ti:9222 | xargs kill)"
            exit 0
        fi
        sleep 1
        echo -n "."
    done

    echo ""
    echo "Server may have failed to start. Check log:"
    cat "$LOG_FILE"
    exit 1
fi
