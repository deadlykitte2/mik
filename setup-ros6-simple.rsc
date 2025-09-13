# MikroTik RouterOS 6 Simple VPN Script
# Self-contained script - no certificate uploads needed!

# ===========================================
# VPN CLIENT CONFIGURATION (Simple Method)
# ===========================================

# Create OpenVPN client interface with pre-shared key
:if ([/interface find name="ovpn-out1"] = "") do={
    /interface ovpn-client add name=ovpn-out1 connect-to=YOUR_VPN_SERVER_IP port=1194 user=client1 password=client1password disabled=no
} else={
    /interface ovpn-client set ovpn-out1 connect-to=YOUR_VPN_SERVER_IP port=1194 user=client1 password=client1password disabled=no
}

# ===========================================
# FIREWALL RULES FOR REMOTE ACCESS
# ===========================================

# Allow Winbox access (port 8291)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8291] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8291 action=accept comment="Allow Winbox Access"
}

# Allow WebFig access (port 80)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=80] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=80 action=accept comment="Allow WebFig HTTP Access"
}

# Allow WebFig HTTPS access (port 443)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=443] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=443 action=accept comment="Allow WebFig HTTPS Access"
}

# Allow SSH access (port 22)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=22] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=22 action=accept comment="Allow SSH Access"
}

# Allow API access (port 8728)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8728] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8728 action=accept comment="Allow API Access"
}

# Allow API-SSL access (port 8729)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8729] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8729 action=accept comment="Allow API-SSL Access"
}

# ===========================================
# NAT RULES FOR VPN TRAFFIC
# ===========================================

# Masquerade VPN traffic
:if ([/ip firewall nat find chain=srcnat out-interface=ovpn-out1] = "") do={
    /ip firewall nat add chain=srcnat out-interface=ovpn-out1 action=masquerade comment="Masquerade VPN Traffic"
}

# ===========================================
# ROUTING CONFIGURATION
# ===========================================

# Add route for VPN server network
:if ([/ip route find dst-address=10.8.0.0/24] = "") do={
    /ip route add dst-address=10.8.0.0/24 gateway=ovpn-out1 comment="Route to VPN Server Network"
}

# ===========================================
# USER MANAGEMENT
# ===========================================

# Create admin user (if not exists)
:if ([/user find name="admin"] = "") do={
    /user add name=admin password=admin group=full comment="Admin User for Remote Access"
}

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
