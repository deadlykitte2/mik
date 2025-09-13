# MikroTik Certificate Setup Script
# Run this FIRST before running the main VPN script

# ===========================================
# STEP 1: UPLOAD CERTIFICATES FIRST
# ===========================================
# Before running this script, you must upload these files to your MikroTik:
# 1. ca.crt (Certificate Authority)
# 2. client1.crt (Client Certificate) 
# 3. client1.key (Client Private Key)
# 4. ta.key (TLS Auth Key)

# Upload via Winbox: Files -> Upload
# Or use FTP/SCP to upload to the router

# ===========================================
# STEP 2: IMPORT CERTIFICATES
# ===========================================

# Import CA certificate
/certificate import file-name=ca.crt
/certificate import file-name=client1.crt
/certificate import file-name=client1.key
/certificate import file-name=ta.key

# ===========================================
# STEP 3: VERIFY CERTIFICATES
# ===========================================

# Check if certificates are imported
/certificate print

# ===========================================
# STEP 4: SET CERTIFICATE NAMES
# ===========================================

# Set the certificate names (adjust if different)
/certificate set name=ca.crt_0 name=ca
/certificate set name=client1.crt_0 name=client1
/certificate set name=client1.key_0 name=client1

# ===========================================
# STEP 5: VERIFY SETUP
# ===========================================

# Check certificate status
/certificate print detail

:log info "Certificate setup complete. Now run the main VPN script."
