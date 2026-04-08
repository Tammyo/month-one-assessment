#!/bin/bash
# Web Server Setup Script - Installs and configures Apache
# Enables password-based SSH login from Bastion

set -e

# ---- Enable password SSH login ----
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
echo "ec2-user:TechCorp@2024!" | chpasswd
systemctl restart sshd

# ---- Install Apache ----
yum update -y
yum install -y httpd

# ---- Get instance metadata ----
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/instance-id)
PRIVATE_IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/local-ipv4)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/availability-zone)

# ---- Create HTML page ----
cat > /var/www/html/index.html <<HTML
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>TechCorp Web Server</title>
  <style>
    body { font-family: Arial, sans-serif; background: #f4f6f9; display: flex;
           justify-content: center; align-items: center; height: 100vh; margin: 0; }
    .card { background: white; border-radius: 12px; padding: 40px 60px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.1); text-align: center; }
    h1 { color: #2c3e50; margin-bottom: 10px; }
    .badge { background: #27ae60; color: white; padding: 4px 12px;
             border-radius: 20px; font-size: 14px; }
    table { margin-top: 24px; width: 100%; border-collapse: collapse; }
    td { padding: 8px 16px; border-bottom: 1px solid #eee; text-align: left; }
    td:first-child { font-weight: bold; color: #555; }
  </style>
</head>
<body>
  <div class="card">
    <h1>&#128640; TechCorp Web Server</h1>
    <span class="badge">&#10003; Healthy</span>
    <table>
      <tr><td>Instance ID</td><td>${INSTANCE_ID}</td></tr>
      <tr><td>Private IP</td><td>${PRIVATE_IP}</td></tr>
      <tr><td>Availability Zone</td><td>${AZ}</td></tr>
      <tr><td>Server Software</td><td>Apache HTTP Server</td></tr>
    </table>
  </div>
</body>
</html>
HTML

# ---- Enable and start Apache ----
systemctl enable httpd
systemctl start httpd

echo "Web server setup complete."
