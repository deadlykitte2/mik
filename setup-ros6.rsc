# MikroTik RouterOS 6 VPN Client Configuration Script
# This script configures the MikroTik router to connect to your OpenVPN server
# and sets up remote management access

# ===========================================
# VPN CLIENT CONFIGURATION
# ===========================================

# Create OpenVPN client interface
# Note: Make sure certificates are uploaded and imported first!
/interface ovpn-client
add name=ovpn-out1 connect-to=YOUR_VPN_SERVER_IP port=1194 user=client1 password=client1password certificate=client1 disabled=no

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
