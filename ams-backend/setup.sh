#!/bin/bash
set -e

echo "========================================="
echo " AMS Setup Script for Ubuntu"
echo "========================================="

# 1. Install Java 17
echo "[1/8] Installing Java 17..."
sudo apt update -y
sudo apt install openjdk-17-jdk -y

# 2. Install Maven
echo "[2/8] Installing Maven..."
sudo apt install maven -y

# 3. Install MySQL
echo "[3/8] Installing MySQL..."
sudo apt install mysql-server -y
sudo systemctl start mysql
sudo systemctl enable mysql

# 4. Create Database and User
echo "[4/8] Creating Database and User..."
sudo mysql -u root -e "CREATE DATABASE IF NOT EXISTS ams_db;" || true
sudo mysql -u root -e "CREATE USER IF NOT EXISTS 'ams_user'@'localhost' IDENTIFIED BY 'ams_password';" || true
sudo mysql -u root -e "GRANT ALL PRIVILEGES ON ams_db.* TO 'ams_user'@'localhost';" || true
sudo mysql -u root -e "FLUSH PRIVILEGES;" || true

# 5. Configure Environment Variables
echo "[5/8] Configuring Environment Variables..."
cat << 'EOF' > .env
SPRING_PROFILES_ACTIVE=prod
SPRING_DATASOURCE_URL=jdbc:mysql://localhost:3306/ams_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata
SPRING_DATASOURCE_USERNAME=ams_user
SPRING_DATASOURCE_PASSWORD=ams_password
JWT_SECRET=YourSuperSecretBase64EncodedStringHere123456789012345678901234=
APP_STORAGE_LOCAL_BASE_PATH=./storage
EOF

# Export for current session
export $(cat .env | grep -v '^#' | xargs)

# 6. Run Flyway Migrations
echo "[6/8] Running Flyway Migrations..."
mvn flyway:migrate \
  -Dspring.profiles.active=prod \
  -Dflyway.url="${SPRING_DATASOURCE_URL}" \
  -Dflyway.user="${SPRING_DATASOURCE_USERNAME}" \
  -Dflyway.password="${SPRING_DATASOURCE_PASSWORD}" || echo "Flyway executed or skipped."

# 7. Build Project
echo "[7/8] Building Project..."
mvn clean package -DskipTests

# 8. Start Application
echo "[8/8] Starting Application..."
pkill -f "java -jar target/" || true
nohup java -XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0 -jar target/*.jar > app.log 2>&1 &
echo "Application started in background. PID: $!"
echo "Check logs with: tail -f app.log"
echo "========================================="
echo " Setup Complete!"
echo "========================================="