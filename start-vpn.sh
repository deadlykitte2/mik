#!/bin/bash

# MikroTik Remote Management VPN Startup Script
# This script sets up and starts the OpenVPN server for MikroTik remote management

echo "=== MikroTik Remote Management VPN Setup ==="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (use sudo)"
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed. Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    systemctl start docker
    systemctl enable docker
    echo "Docker installed successfully"
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Docker Compose is not installed. Installing Docker Compose..."
    curl -L "https://github.com/docker/compose/releases/download/v2.20.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo "Docker Compose installed successfully"
fi

# Get server IP
echo "Please enter your server's public IP address:"
read SERVER_IP

if [ -z "$SERVER_IP" ]; then
    echo "Error: Server IP is required"
    exit 1
fi

# Update configuration files with server IP
echo "Updating configuration files with server IP: $SERVER_IP"
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" openvpn-server.conf
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" setup-ros6.rsc
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" setup-ros7.rsc
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" docker-compose.yml

# Generate certificates if they don't exist
if [ ! -d "openvpn-certs" ] || [ ! -f "openvpn-certs/ca.crt" ]; then
    echo "Generating certificates..."
    chmod +x generate-keys.sh
    ./generate-keys.sh
else
    echo "Certificates already exist, skipping generation"
fi

# Create necessary directories
mkdir -p openvpn-certs
mkdir -p logs

# Set proper permissions
chmod 600 openvpn-certs/*.key
chmod 644 openvpn-certs/*.crt
chmod 644 openvpn-certs/*.pem

# Start the services
echo "Starting OpenVPN server and proxy..."
docker-compose up -d

# Wait for services to start
echo "Waiting for services to start..."
sleep 10

# Check if services are running
if docker-compose ps | grep -q "Up"; then
    echo ""
    echo "=== VPN Server Started Successfully ==="
    echo ""
    echo "Your MikroTik routers can now connect using:"
    echo "- Server IP: $SERVER_IP"
    echo "- Port: 1194 (UDP)"
    echo "- Username: client1"
    echo "- Password: client1password"
    echo ""
    echo "Remote access will be available at:"
    echo "- Winbox: $SERVER_IP:8280"
    echo "- WebFig: http://$SERVER_IP:8340"
    echo "- SSH: ssh admin@$SERVER_IP -p 22112"
    echo "- API: $SERVER_IP:9280"
    echo "- API-SSL: $SERVER_IP:9281"
    echo ""
    echo "Upload the appropriate script to your MikroTik router:"
    echo "- RouterOS 6: setup-ros6.rsc"
    echo "- RouterOS 7: setup-ros7.rsc"
    echo ""
    echo "Then run: /import setup-ros6.rsc (or setup-ros7.rsc)"
    echo ""
    echo "To view logs: docker-compose logs -f"
    echo "To stop services: docker-compose down"
else
    echo "Error: Failed to start services"
    echo "Check logs with: docker-compose logs"
    exit 1
fi
