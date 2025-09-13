#!/bin/bash

# Simple MikroTik VPN Setup Script
# This creates a VPN server that works with simple username/password authentication

echo "=== Simple MikroTik VPN Setup ==="
echo "This setup uses username/password authentication (no certificate uploads needed)"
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
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" openvpn-server-simple.conf
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" setup-ros6-simple.rsc
sed -i "s/YOUR_VPN_SERVER_IP/$SERVER_IP/g" docker-compose-simple.yml

# Make check-user.sh executable
chmod +x check-user.sh

# Start the services
echo "Starting simple OpenVPN server..."
docker-compose -f docker-compose-simple.yml up -d

# Wait for services to start
echo "Waiting for services to start..."
sleep 10

# Check if services are running
if docker-compose -f docker-compose-simple.yml ps | grep -q "Up"; then
    echo ""
    echo "=== Simple VPN Server Started Successfully ==="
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
    echo "Upload setup-ros6-simple.rsc to your MikroTik router"
    echo "Then run: /import setup-ros6-simple.rsc"
    echo ""
    echo "No certificate files need to be uploaded!"
    echo "The VPN connection will start immediately!"
    echo ""
    echo "To view logs: docker-compose -f docker-compose-simple.yml logs -f"
    echo "To stop services: docker-compose -f docker-compose-simple.yml down"
else
    echo "Error: Failed to start services"
    echo "Check logs with: docker-compose -f docker-compose-simple.yml logs"
    exit 1
fi
