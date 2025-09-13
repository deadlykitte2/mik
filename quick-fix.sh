#!/bin/bash

# Quick Fix Script for MikroTik Certificate Error
# This script helps you get the certificates ready for upload

echo "=== MikroTik Certificate Quick Fix ==="
echo ""

# Check if certificates exist
if [ ! -d "openvpn-certs" ] || [ ! -f "openvpn-certs/ca.crt" ]; then
    echo "Generating certificates..."
    chmod +x generate-keys.sh
    ./generate-keys.sh
else
    echo "Certificates already exist"
fi

# Create a package for easy upload
echo "Creating certificate package for MikroTik upload..."
mkdir -p mikrotik-upload
cp openvpn-certs/ca.crt mikrotik-upload/
cp openvpn-certs/client1.crt mikrotik-upload/
cp openvpn-certs/client1.key mikrotik-upload/
cp openvpn-certs/ta.key mikrotik-upload/

# Create a simple upload script
cat > mikrotik-upload/upload-instructions.txt << 'EOF'
MikroTik Certificate Upload Instructions
=======================================

1. Upload these 4 files to your MikroTik router:
   - ca.crt
   - client1.crt
   - client1.key
   - ta.key

2. Upload via Winbox: Files → Upload
   OR use FTP/SCP to upload to the router

3. Run this command on your MikroTik router:
   /import mikrotik-certificate-setup.rsc

4. Then run the main VPN script:
   /import setup-ros6.rsc

Files to upload:
- ca.crt (Certificate Authority)
- client1.crt (Client Certificate)
- client1.key (Client Private Key)
- ta.key (TLS Auth Key)
EOF

echo ""
echo "=== Certificate Package Created ==="
echo "Files ready for upload in 'mikrotik-upload' directory:"
ls -la mikrotik-upload/
echo ""
echo "Next steps:"
echo "1. Upload the 4 certificate files to your MikroTik router"
echo "2. Run: /import mikrotik-certificate-setup.rsc"
echo "3. Run: /import setup-ros6.rsc"
echo ""
echo "Upload instructions saved in: mikrotik-upload/upload-instructions.txt"
