#!/bin/bash

# Update system and install Apache
apt update -y
apt install -y apache2 unzip

# Install AWS CLI v2
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Fetch Instance ID (supports IMDSv2 and IMDSv1 fallback)
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" || true)

if [ -n "$TOKEN" ]; then
    INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
        http://169.254.169.254/latest/meta-data/instance-id)
else
    INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
fi

# Create index.html
cat << EOF > /var/www/html/index.html
<!DOCTYPE html>
<html>
<head>
 <title>My Portfolio</title>
 <style>
  @keyframes colorChange {
    0% { color: red; }
    50% { color: green; }
    100% { color: blue; }
  }
  h1 { animation: colorChange 2s infinite; }
 </style>
</head>
<body>
  <h1>Terraform Project Server 1</h1>
  <h2>Instance ID: <span style="color:red">$INSTANCE_ID</span></h2>
  <p>Welcome to TechWorld</p>
</body>
</html>
EOF

# Start Apache
systemctl restart apache2
systemctl enable apache2
