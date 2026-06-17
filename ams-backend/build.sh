#!/bin/bash
set -e

echo "========================================="
echo " Building AMS Project"
echo "========================================="

# Load environment variables if they exist
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

echo "Running Maven clean and package..."
mvn clean package -DskipTests

echo "========================================="
echo " Build Successful!"
echo " JAR located in: target/ams-backend-1.0.0.jar"
echo "========================================="