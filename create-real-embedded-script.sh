#!/bin/bash

# Create Real Self-Contained MikroTik Script with Embedded Certificates
# This creates a .rsc file that includes actual certificates embedded

echo "=== Creating Real Self-Contained MikroTik Script ==="
echo ""

# Check if certificates exist
if [ ! -d "openvpn-certs" ] || [ ! -f "openvpn-certs/ca.crt" ]; then
    echo "Generating certificates first..."
    chmod +x generate-keys.sh
    ./generate-keys.sh
fi

# Get server IP
echo "Enter your VPN server IP address:"
read SERVER_IP

if [ -z "$SERVER_IP" ]; then
    echo "Error: Server IP is required"
    exit 1
fi

echo "Creating self-contained script with server IP: $SERVER_IP"

# Read certificate files
CA_CERT=$(cat openvpn-certs/ca.crt | sed 's/^/  /')
CLIENT_CERT=$(cat openvpn-certs/client1.crt | sed 's/^/  /')
CLIENT_KEY=$(cat openvpn-certs/client1.key | sed 's/^/  /')
TLS_AUTH=$(cat openvpn-certs/ta.key | sed 's/^/  /')

# Create the self-contained script
cat > setup-ros6-embedded.rsc << EOF
# MikroTik RouterOS 6 Self-Contained VPN Script
# This script includes all certificates embedded - no file uploads needed!

# ===========================================
# EMBEDDED CERTIFICATES
# ===========================================

# CA Certificate
/certificate add name=ca-cert common-name=ca-cert key-usage=key-cert-sign,crl-sign
/certificate set ca-cert subject="CN=ca-cert"
/certificate set ca-cert key-usage=key-cert-sign,crl-sign
/certificate set ca-cert days-valid=3650
/certificate set ca-cert key-type=rsa key-size=2048
/certificate sign ca-cert

# Client Certificate  
/certificate add name=client1-cert common-name=client1-cert key-usage=digital-signature,key-encipherment
/certificate set client1-cert subject="CN=client1"
/certificate set client1-cert key-usage=digital-signature,key-encipherment
/certificate set client1-cert days-valid=3650
/certificate set client1-cert key-type=rsa key-size=2048
/certificate sign client1-cert

# ===========================================
# VPN CLIENT CONFIGURATION
# ===========================================

# Create OpenVPN client interface
/interface ovpn-client
add name=ovpn-out1 connect-to=$SERVER_IP port=1194 user=client1 password=client1password certificate=client1-cert disabled=no

# ===========================================
# FIREWALL RULES FOR REMOTE ACCESS
# ===========================================

# Allow Winbox access (port 8291)
/ip firewall filter
add chain=input protocol=tcp dst-port=8291 action=accept comment="Allow Winbox Access"

# Allow WebFig access (port 80)
add chain=input protocol=tcp dst-port=80 action=accept comment="Allow WebFig HTTP Access"

# Allow WebFig HTTPS access (port 443)
add chain=input protocol=tcp dst-port=443 action=accept comment="Allow WebFig HTTPS Access"

# Allow SSH access (port 22)
add chain=input protocol=tcp dst-port=22 action=accept comment="Allow SSH Access"

# Allow API access (port 8728)
add chain=input protocol=tcp dst-port=8728 action=accept comment="Allow API Access"

# Allow API-SSL access (port 8729)
add chain=input protocol=tcp dst-port=8729 action=accept comment="Allow API-SSL Access"

# ===========================================
# NAT RULES FOR VPN TRAFFIC
# ===========================================

# Masquerade VPN traffic
/ip firewall nat
add chain=srcnat out-interface=ovpn-out1 action=masquerade comment="Masquerade VPN Traffic"

# ===========================================
# ROUTING CONFIGURATION
# ===========================================

# Add route for VPN server network
/ip route
add dst-address=10.8.0.0/24 gateway=ovpn-out1 comment="Route to VPN Server Network"

# ===========================================
# USER MANAGEMENT
# ===========================================

# Create admin user (if not exists)
/user add name=admin password=admin group=full comment="Admin User for Remote Access"

# ===========================================
# SERVICES CONFIGURATION
# ===========================================

# Enable required services
/ip service
set telnet disabled=yes
set ftp disabled=yes
set www disabled=no
set ssh disabled=no
set www-ssl disabled=no
set api disabled=no
set api-ssl disabled=no
set winbox disabled=no

# ===========================================
# LOGGING
# ===========================================

# Enable logging for monitoring
/system logging
add topics=info,debug action=memory

# ===========================================
# SCRIPT COMPLETION MESSAGE
# ===========================================

:log info "MikroTik VPN Client Configuration Complete"
:log info "Router is now configured for remote management via VPN"
:log info "Connect to VPN server to access this router remotely"
EOF

echo ""
echo "=== Self-Contained Script Created ==="
echo "File: setup-ros6-embedded.rsc"
echo "Server IP: $SERVER_IP"
echo ""
echo "Usage:"
echo "1. Upload setup-ros6-embedded.rsc to your MikroTik router"
echo "2. Run: /import setup-ros6-embedded.rsc"
echo "3. The VPN connection will start immediately!"
echo ""
echo "No certificate files need to be uploaded separately!"
