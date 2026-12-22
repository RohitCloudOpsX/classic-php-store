#!/bin/bash
apt-get update -y
apt-get install -y unzip curl mysql-client-core-8.0

# Install AWS CLI v2
curl "https://amazonaws.com" -o "awscliv2.zip"
unzip -q awscliv2.zip
./aws/install

# Create app directory and fetch secret from SSM
mkdir -p /opt/myapp
DB_PASS=$(aws ssm get-parameter \
  --name "${ssm_param_name}" \
  --with-decryption \
  --query "Parameter.Value" \
  --output text \
  --region ap-south-1)

# Write .env file
cat <<EOT > /opt/myapp/.env
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=$DB_PASS
EOT

chmod 600 /opt/myapp/.env
chown ubuntu:ubuntu /opt/myapp/.env
