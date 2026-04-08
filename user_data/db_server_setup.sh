#!/bin/bash
# DB Server Setup Script - Installs and configures PostgreSQL
# Enables password-based SSH login from Bastion

set -e

# ---- Enable password SSH login ----
sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
echo "ec2-user:TechCorp@2024!" | chpasswd
systemctl restart sshd

# ---- Install PostgreSQL ----
yum update -y
amazon-linux-extras enable postgresql14
yum install -y postgresql postgresql-server

# ---- Initialize the database ----
postgresql-setup initdb

# ---- Configure PostgreSQL to allow password authentication ----
PG_HBA="/var/lib/pgsql/data/pg_hba.conf"

# Replace ident auth with md5 for local and host connections
sed -i 's/^local\s\+all\s\+all\s\+peer/local   all             all                                     md5/' $PG_HBA
sed -i 's/^host\s\+all\s\+all\s\+127\.0\.0\.1\/32\s\+ident/host    all             all             127.0.0.1\/32            md5/' $PG_HBA
sed -i 's/^host\s\+all\s\+all\s\+::1\/128\s\+ident/host    all             all             ::1\/128                 md5/' $PG_HBA

# Allow connections from the VPC CIDR (web servers in private subnets)
echo "host    all             all             10.0.0.0/16             md5" >> $PG_HBA

# Configure PostgreSQL to listen on all interfaces
PG_CONF="/var/lib/pgsql/data/postgresql.conf"
sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" $PG_CONF

# ---- Enable and start PostgreSQL ----
systemctl enable postgresql
systemctl start postgresql

# ---- Create application database and user ----
sudo -u postgres psql <<SQL
-- Create application user
CREATE USER techcorp_user WITH PASSWORD 'TechCorp@DB2024!';

-- Create application database
CREATE DATABASE techcorp_db OWNER techcorp_user;

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE techcorp_db TO techcorp_user;

-- Verify setup
\l
\du
SQL

echo "PostgreSQL setup complete."
echo "DB User: techcorp_user"
echo "DB Name: techcorp_db"
echo "Connect: psql -h localhost -U techcorp_user -d techcorp_db"
