# MikroTik RouterOS 6 Safe VPN Script
# This script safely handles existing configurations and won't cause errors

# ===========================================
# VPN CLIENT CONFIGURATION (Safe Method)
# ===========================================

# Create OpenVPN client interface (safe method)
:if ([/interface find name="ovpn-out1"] = "") do={
    /interface ovpn-client add name=ovpn-out1 connect-to=YOUR_VPN_SERVER_IP port=1194 user=client1 password=client1password disabled=no
    :log info "OpenVPN interface created"
} else={
    /interface ovpn-client set ovpn-out1 connect-to=YOUR_VPN_SERVER_IP port=1194 user=client1 password=client1password disabled=no
    :log info "OpenVPN interface updated"
}

# ===========================================
# FIREWALL RULES FOR REMOTE ACCESS (Safe Method)
# ===========================================

# Allow Winbox access (port 8291)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8291] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8291 action=accept comment="Allow Winbox Access"
    :log info "Winbox firewall rule added"
}

# Allow WebFig access (port 80)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=80] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=80 action=accept comment="Allow WebFig HTTP Access"
    :log info "WebFig HTTP firewall rule added"
}

# Allow WebFig HTTPS access (port 443)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=443] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=443 action=accept comment="Allow WebFig HTTPS Access"
    :log info "WebFig HTTPS firewall rule added"
}

# Allow SSH access (port 22)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=22] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=22 action=accept comment="Allow SSH Access"
    :log info "SSH firewall rule added"
}

# Allow API access (port 8728)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8728] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8728 action=accept comment="Allow API Access"
    :log info "API firewall rule added"
}

# Allow API-SSL access (port 8729)
:if ([/ip firewall filter find chain=input protocol=tcp dst-port=8729] = "") do={
    /ip firewall filter add chain=input protocol=tcp dst-port=8729 action=accept comment="Allow API-SSL Access"
    :log info "API-SSL firewall rule added"
}

# ===========================================
# NAT RULES FOR VPN TRAFFIC (Safe Method)
# ===========================================

# Masquerade VPN traffic
:if ([/ip firewall nat find chain=srcnat out-interface=ovpn-out1] = "") do={
    /ip firewall nat add chain=srcnat out-interface=ovpn-out1 action=masquerade comment="Masquerade VPN Traffic"
    :log info "VPN NAT rule added"
}

# ===========================================
# ROUTING CONFIGURATION (Safe Method)
# ===========================================

# Add route for VPN server network
:if ([/ip route find dst-address=10.8.0.0/24] = "") do={
    /ip route add dst-address=10.8.0.0/24 gateway=ovpn-out1 comment="Route to VPN Server Network"
    :log info "VPN route added"
}

# ===========================================
# USER MANAGEMENT (Safe Method)
# ===========================================

# Create admin user (if not exists)
:if ([/user find name="admin"] = "") do={
    /user add name=admin password=admin group=full comment="Admin User for Remote Access"
    :log info "Admin user created"
} else={
    :log info "Admin user already exists"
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
:if ([/system logging find topics=info,debug] = "") do={
    /system logging add topics=info,debug action=memory
    :log info "Logging configured"
}

# ===========================================
# SCRIPT COMPLETION MESSAGE
# ===========================================

:log info "MikroTik VPN Client Configuration Complete"
:log info "Router is now configured for remote management via VPN"
:log info "Connect to VPN server to access this router remotely"
