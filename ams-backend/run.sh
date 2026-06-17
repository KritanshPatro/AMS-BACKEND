#!/bin/bash
set -e

echo "========================================="
echo " Starting AMS Application"
echo "========================================="

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
else
    echo "Warning: .env file not found. Using defaults."
fi

# Stop any existing instance
echo "Stopping existing instances..."
pkill -f "java -jar target/" || true

# Start the application
echo "Starting new instance..."
nohup java -XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -jar target/*.jar > app.log 2>&1 &
APP_PID=$!

echo "========================================="
echo " Application Started!"
echo " PID: $APP_PID"
echo " Logs: tail -f app.log"
echo "========================================="