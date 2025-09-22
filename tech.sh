#!/bin/bash

STAGE=$1
if [ -z "$STAGE" ]; then
  echo "Usage: $0 <Dev|Prod>"
  exit 1
fi

# Load stage config
source "${STAGE,,}_config.env"

# Update system & install Java 21
sudo apt update -y
sudo apt install -y openjdk-21-jdk maven git awscli

# Clone repo & build
git clone https://github.com/your-org/your-repo.git
cd your-repo
mvn clean package

# Run app
java -jar target/techeazy-devops-0.0.1-SNAPSHOT.jar &

# Health check on port 80
sleep 10
curl -I http://localhost:$APP_PORT || { echo "App failed!"; exit 1; }

# Auto stop after 30 minutes
INSTANCE_ID=$(curl -s http://13.235.60.129/latest/meta-data/instance-id)
echo "Instance $INSTANCE_ID will stop after 30 minutes..."
sleep 1800
aws ec2 stop-instances --instance-ids $INSTANCE_ID --region $AWS_REGION
