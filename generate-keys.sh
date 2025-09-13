#!/bin/bash

# OpenVPN Certificate Authority and Key Generation Script
# This script generates all necessary certificates and keys for OpenVPN server

echo "=== OpenVPN Certificate and Key Generation ==="
echo "This script will generate all necessary certificates for your OpenVPN server"
echo ""

# Create directory for certificates
mkdir -p openvpn-certs
cd openvpn-certs

# Set up EasyRSA if not present
if [ ! -d "easy-rsa" ]; then
    echo "Downloading EasyRSA..."
    wget https://github.com/OpenVPN/easy-rsa/releases/download/v3.1.0/EasyRSA-3.1.0.tgz
    tar -xzf EasyRSA-3.1.0.tgz
    mv EasyRSA-3.1.0 easy-rsa
fi

cd easy-rsa

# Initialize PKI
echo "Initializing PKI..."
./easyrsa init-pki

# Build CA
echo "Building Certificate Authority..."
./easyrsa build-ca nopass

# Generate server certificate
echo "Generating server certificate..."
./easyrsa build-server-full server nopass

# Generate client certificate
echo "Generating client certificate..."
./easyrsa build-client-full client1 nopass

# Generate Diffie-Hellman parameters
echo "Generating Diffie-Hellman parameters..."
./easyrsa gen-dh

# Generate TLS auth key
echo "Generating TLS auth key..."
openvpn --genkey --secret ta.key

# Copy files to parent directory
echo "Copying certificates to openvpn-certs directory..."
cp pki/ca.crt ../
cp pki/issued/server.crt ../
cp pki/private/server.key ../
cp pki/dh.pem ../dh2048.pem
cp pki/issued/client1.crt ../
cp pki/private/client1.key ../
cp ta.key ../

# Create client configuration
echo "Creating client configuration..."
cat > ../client1.ovpn << 'EOF'
client
dev tun
proto udp
remote YOUR_VPN_SERVER_IP 1194
resolv-retry infinite
nobind
persist-key
persist-tun
cipher AES-256-CBC
auth SHA256
verb 3

<ca>
# CA certificate will be inserted here
</ca>

<cert>
# Client certificate will be inserted here
</cert>

<key>
# Client private key will be inserted here
</key>

<tls-auth>
# TLS auth key will be inserted here
</tls-auth>
EOF

# Insert certificates into client config
echo "Inserting certificates into client configuration..."
sed -i "/<ca>/r pki/ca.crt" ../client1.ovpn
sed -i "/<cert>/r pki/issued/client1.crt" ../client1.ovpn
sed -i "/<key>/r pki/private/client1.key" ../client1.ovpn
sed -i "/<tls-auth>/r ta.key" ../client1.ovpn

cd ..

echo ""
echo "=== Certificate Generation Complete ==="
echo "Files created in openvpn-certs directory:"
echo "- ca.crt (Certificate Authority)"
echo "- server.crt (Server Certificate)"
echo "- server.key (Server Private Key)"
echo "- dh2048.pem (Diffie-Hellman Parameters)"
echo "- client1.crt (Client Certificate)"
echo "- client1.key (Client Private Key)"
echo "- ta.key (TLS Auth Key)"
echo "- client1.ovpn (Client Configuration File)"
echo ""
echo "Next steps:"
echo "1. Copy these files to your OpenVPN server"
echo "2. Update the server configuration with correct paths"
echo "3. Update client configuration with your server IP"
echo "4. Start the OpenVPN server"
